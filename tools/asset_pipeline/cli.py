#!/usr/bin/env python3
"""Hoa Nắng School — Reproducible Build-Time AI SVG & Multi-Density Asset Pipeline CLI.

Commands:
  inventory   List manifest assets, statuses, providers, and disk integrity.
  plan        Show execution plan and cost ceiling (--pilot, --dry-run default).
  generate    Run provider adapters into staging candidates/ (safe --dry-run by default).
  vectorize   Trace raster masters into candidate SVGs via pinned VTracer (with cache-skip & --resume).
  optimize    Run SVGO + pre/post security sanitizer on candidates/assets (with cache-skip).
  density     Build Flutter multi-density WebP/PNG variants (1x/2x/3x/4x) without upscaling.
  validate    Run schema, SVG XML security, budget, and optional Flutter compiler checks.
  preview     Render Light/Dark visual QA contact sheet via pinned Resvg.
  promote     Atomically promote validated & licensed candidates into assets/ + SHA-256 + provenance.
  registry    Generate or CI-check lib/core/assets/app_assets.dart + pubspec.yaml + unused/duplicates.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

# Allow running directly via `python tools/asset_pipeline/cli.py ...`
PIPELINE_ROOT = Path(__file__).resolve().parent
if str(PIPELINE_ROOT) not in sys.path:
    sys.path.insert(0, str(PIPELINE_ROOT))

from generate_density import generate_density_variants
from manifest import (
    build_provenance_record,
    compute_asset_cache_key,
    load_manifest,
    mobile_root_from,
    save_manifest,
    sha256_file,
)
from optimize_svg import optimize_svg_file, verify_flutter_vector_compile
from providers.base import ProviderBlockedError, ProviderBudgetError, ProviderRequest
from providers.gemini_image import GeminiImageProvider
from providers.local_vector import LocalVectorProvider
from providers.recraft_vector import RecraftVectorProvider
from registry import audit_asset_usage_and_duplicates, write_or_check_registry
from render_preview import build_contact_sheet
from validate_svg import validate_svg_file
from vectorize import VectorizeOptions, vectorize_raster_to_svg

PROVIDERS = {
    "local-vector": LocalVectorProvider(),
    "gemini-image": GeminiImageProvider(),
    "recraft-vector": RecraftVectorProvider(),
}

CHECKPOINT_FILENAME = ".pipeline_checkpoint.json"


def _load_checkpoint(candidates_dir: Path) -> dict[str, Any]:
    cp = candidates_dir / CHECKPOINT_FILENAME
    if not cp.exists():
        return {"jobs": {}}
    try:
        data = json.loads(cp.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) and isinstance(data.get("jobs"), dict) else {"jobs": {}}
    except Exception:  # noqa: BLE001
        return {"jobs": {}}


def _save_checkpoint(candidates_dir: Path, checkpoint: dict[str, Any]) -> None:
    candidates_dir.mkdir(parents=True, exist_ok=True)
    cp = candidates_dir / CHECKPOINT_FILENAME
    tmp = cp.with_suffix(".tmp.json")
    tmp.write_text(json.dumps(checkpoint, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    tmp.replace(cp)


def _select_assets(data: dict[str, Any], ids: list[str] | None, pilot_only: bool = False) -> list[dict[str, Any]]:
    items = data["assets"]
    if pilot_only:
        items = [x for x in items if x.get("pilot", False)]
    if ids:
        wanted = set(ids)
        found = [x for x in items if x["id"] in wanted]
        missing = wanted - {x["id"] for x in found}
        if missing:
            raise SystemExit(f"Unknown asset id(s): {', '.join(sorted(missing))}")
        return found
    return items


def cmd_inventory(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    print(f"Manifest: {manifest_path.relative_to(mobile_root)} | style={data['styleVersion']} | total={len(data['assets'])}")
    print(f"{'ID':28} {'FMT':5} {'PROVIDER':20} {'STATUS':16} {'LICENSE':10} {'DISK':6}")
    for item in data["assets"]:
        exists = "OK" if (mobile_root / item["output"]).exists() else "MISS"
        print(
            f"{item['id']:28} {item['format']:5} {item.get('provider','-'):20} "
            f"{item['status']:16} {item['licenseStatus']:10} {exists:6}"
        )
    return 0


def cmd_plan(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids, pilot_only=args.pilot)
    total_cost = 0.0
    print(f"PLAN ({'DRY-RUN' if args.dry_run else 'EXECUTE'} | {len(items)} assets):")
    for item in items:
        prov_name = item.get("provider", "local-vector")
        prov = PROVIDERS.get(prov_name)
        est = prov.capabilities().estimated_cost_usd if prov else 0.0
        if item["status"] == "approved":
            est = 0.0
        total_cost += est
        cache_key, _ = compute_asset_cache_key(item, data["styleVersion"], mobile_root)
        print(
            f"  - {item['id']:26} job={item['id']}-{cache_key[:8]} provider={prov_name:18} "
            f"fmt={item['format']:4} status={item['status']:10} est_usd=${est:.2f} -> {item['output']}"
        )
    print(f"Estimated maximum provider cost (pending assets): ${total_cost:.2f} USD")
    return 0


def cmd_generate(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids, pilot_only=args.pilot)
    candidates_dir = mobile_root / "design_sources/candidates"
    checkpoint = _load_checkpoint(candidates_dir)
    budget_left = float(args.budget_usd)
    failures = 0

    # Safe-by-default: dry-run unless caller explicitly passes --execute or --allow-paid.
    effective_dry_run = True if args.dry_run else not (args.execute or args.allow_paid)

    for item in items:
        prov_name = item.get("provider", "local-vector")
        prov = PROVIDERS.get(prov_name)
        if prov is None:
            print(f"[SKIP] {item['id']}: managed external/manual concept provider '{prov_name}'")
            continue

        cache_key, _ = compute_asset_cache_key(item, data["styleVersion"], mobile_root)
        job_id = f"generate:{item['id']}:{cache_key[:12]}"
        prev = checkpoint["jobs"].get(job_id)
        if args.resume and not args.force and prev and prev.get("status") == "done":
            prev_path = prev.get("output")
            if prev_path and (mobile_root / prev_path).exists():
                print(f"[RESUME SKIP] {item['id']} ({job_id}) already completed -> {prev_path}")
                continue

        prompt = ""
        if item.get("promptFile"):
            pf = mobile_root / item["promptFile"]
            if pf.exists():
                prompt = pf.read_text(encoding="utf-8").strip()

        req = ProviderRequest(
            asset_id=item["id"],
            prompt=prompt,
            requested_format=item["format"],
            aspect_ratio=f"{item['logicalSize'][0]}:{item['logicalSize'][1]}",
            model=str(item.get("model") or ""),
            dry_run=effective_dry_run,
            allow_paid=args.allow_paid,
            budget_remaining_usd=budget_left,
        )
        try:
            res = prov.generate(req, candidates_dir)
            if res.cost_usd and not res.dry_run:
                budget_left = max(0.0, budget_left - res.cost_usd)
            if res.dry_run:
                print(f"[DRY-RUN] {item['id']} ({job_id}) via {res.provider} ({res.model}) est=${res.cost_usd or 0.0:.2f}")
            else:
                rel_out = res.local_path.relative_to(mobile_root).as_posix() if res.local_path else None
                checkpoint["jobs"][job_id] = {
                    "status": "done",
                    "output": rel_out,
                    "cacheKey": cache_key,
                    "updatedAt": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
                }
                _save_checkpoint(candidates_dir, checkpoint)
                print(f"[GENERATED] {item['id']} ({job_id}) -> {rel_out} ({res.actual_mime})")
        except (ProviderBlockedError, ProviderBudgetError) as exc:
            print(f"[BLOCKED] {item['id']}: {exc}")
            failures += 1
        except Exception as exc:  # noqa: BLE001
            print(f"[ERROR] {item['id']}: {exc}")
            failures += 1

    return 1 if failures else 0


def cmd_vectorize(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids)
    candidates_dir = mobile_root / "design_sources/candidates"
    checkpoint = _load_checkpoint(candidates_dir)
    ran = 0
    skipped = 0

    for item in items:
        if item["format"] != "svg":
            continue
        src_rel = item.get("source")
        if not src_rel or src_rel.endswith(".svg"):
            continue
        if args.pending and item["status"] == "approved":
            continue
        src_path = mobile_root / src_rel
        if not src_path.exists():
            print(f"[ERROR] {item['id']}: master raster missing at {src_rel}")
            return 1

        cache_key, _ = compute_asset_cache_key(item, data["styleVersion"], mobile_root)
        job_id = f"vectorize:{item['id']}:{cache_key[:12]}"
        dst_svg = candidates_dir / f"{item['id']}_vtraced.svg"
        prev = checkpoint["jobs"].get(job_id)
        if not args.force and dst_svg.exists() and prev and prev.get("cacheKey") == cache_key and prev.get("status") == "done":
            print(f"[CACHE HIT] {item['id']} ({job_id}) -> {dst_svg.relative_to(mobile_root)}")
            skipped += 1
            continue

        vb = tuple(int(v) for v in item["viewBox"])
        vcfg = item.get("vectorizeOptions", {})
        opts = VectorizeOptions(
            target_viewbox=(vb[0], vb[1], vb[2], vb[3]),
            work_size=tuple(vcfg.get("workSize", [512, 512])),  # type: ignore[arg-type]
            strip_white_bg=bool(vcfg.get("stripWhiteBg", True)),
            quantize_colors=vcfg.get("quantizeColors", 10),
            filter_speckle=int(vcfg.get("filterSpeckle", 12)),
            color_precision=int(vcfg.get("colorPrecision", 5)),
            layer_difference=int(vcfg.get("layerDifference", 24)),
            corner_threshold=int(vcfg.get("cornerThreshold", 60)),
            length_threshold=float(vcfg.get("lengthThreshold", 5.0)),
            splice_threshold=int(vcfg.get("spliceThreshold", 45)),
        )
        vectorize_raster_to_svg(src_path, dst_svg, options=opts)
        checkpoint["jobs"][job_id] = {
            "status": "done",
            "output": dst_svg.relative_to(mobile_root).as_posix(),
            "cacheKey": cache_key,
            "updatedAt": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
        }
        _save_checkpoint(candidates_dir, checkpoint)
        print(f"[VECTORIZED] {item['id']} ({job_id}) -> {dst_svg.relative_to(mobile_root)} ({dst_svg.stat().st_size} B)")
        ran += 1

    print(f"Vectorized {ran} asset(s), skipped {skipped} cached.")
    return 0


def cmd_optimize(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids)
    candidates_dir = mobile_root / "design_sources/candidates"
    checkpoint = _load_checkpoint(candidates_dir)
    errors = 0

    for item in items:
        if item["format"] != "svg":
            continue
        cand_vtraced = candidates_dir / f"{item['id']}_vtraced.svg"
        cand_gen = candidates_dir / f"{item['id']}_c0.svg"
        src_svg = (
            cand_vtraced
            if cand_vtraced.exists()
            else (cand_gen if cand_gen.exists() else mobile_root / item["output"])
        )
        if not src_svg.exists():
            print(f"[SKIP] {item['id']}: no SVG candidate or output found")
            continue

        cache_key, _ = compute_asset_cache_key(item, data["styleVersion"], mobile_root)
        src_digest = sha256_file(src_svg)
        job_id = f"optimize:{item['id']}:{src_digest[:12]}"
        dst_svg = candidates_dir / f"{item['id']}_opt.svg"
        prev = checkpoint["jobs"].get(job_id)
        if (
            not args.force
            and dst_svg.exists()
            and prev
            and prev.get("cacheKey") == cache_key
            and prev.get("srcHash") == src_digest
            and prev.get("status") == "done"
        ):
            print(f"[CACHE HIT] {item['id']} ({job_id}) -> {dst_svg.relative_to(mobile_root)}")
            continue

        res = optimize_svg_file(
            src_svg,
            dst_svg,
            expected_viewbox=item["viewBox"],
            max_bytes=item["maxBytes"],
            max_drawables=item["maxDrawables"],
        )
        if not res.ok:
            print(f"[FAIL] {item['id']}: {'; '.join(res.errors)}")
            errors += 1
        else:
            checkpoint["jobs"][job_id] = {
                "status": "done",
                "output": dst_svg.relative_to(mobile_root).as_posix(),
                "cacheKey": cache_key,
                "srcHash": src_digest,
                "updatedAt": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
            }
            _save_checkpoint(candidates_dir, checkpoint)
            saved = res.bytes_before - res.bytes_after
            print(
                f"[OPTIMIZED] {item['id']}: {res.bytes_before} B -> {res.bytes_after} B "
                f"(saved {saved} B) -> {dst_svg.relative_to(mobile_root)}"
            )

    return 1 if errors else 0


def cmd_density(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids)
    candidates_dir = mobile_root / "design_sources/candidates"
    checkpoint = _load_checkpoint(candidates_dir)

    for item in items:
        if item["format"] == "svg":
            continue
        master = mobile_root / item["source"]
        base_out = mobile_root / item["output"]
        cache_key, _ = compute_asset_cache_key(item, data["styleVersion"], mobile_root)
        job_id = f"density:{item['id']}:{cache_key[:12]}"
        prev = checkpoint["jobs"].get(job_id)
        if not args.force and base_out.exists() and prev and prev.get("cacheKey") == cache_key and prev.get("status") == "done":
            print(f"[CACHE HIT] {item['id']} ({job_id}) -> {item['output']}")
            continue

        lw, lh = int(item["logicalSize"][0]), int(item["logicalSize"][1])
        reports = generate_density_variants(
            master,
            base_out,
            logical_size=(lw, lh),
            densities=[float(d) for d in item["densities"]],
            fmt=item["format"],
            max_bytes_per_variant=int(item["maxBytesPerVariant"]),
        )
        checkpoint["jobs"][job_id] = {
            "status": "done",
            "output": item["output"],
            "cacheKey": cache_key,
            "updatedAt": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
        }
        _save_checkpoint(candidates_dir, checkpoint)
        for rep in reports:
            print(
                f"[DENSITY] {item['id']} {rep.density}x -> {rep.path.relative_to(mobile_root)} "
                f"({rep.width}x{rep.height}, {rep.byte_size} B, RGBA {rep.rgba_decode_bytes/1024:.0f} KiB)"
            )
    return 0


def _conversion_steps_for(item: dict[str, Any]) -> list[str]:
    if item["format"] == "svg":
        if item.get("source") and not str(item["source"]).endswith(".svg"):
            return ["concept-master", "preprocess-srgb", "vtracer-poster-spline", "validate-svg", "svgo", "validate-svg"]
        return ["local-geometric-svg", "validate-svg", "svgo", "validate-svg"]
    return ["concept-master", "pillow-lanczos-density", f"encode-{item['format']}"]


def cmd_promote(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids)
    candidates_dir = mobile_root / "design_sources/candidates"
    promoted = 0
    unchanged = 0

    for item in items:
        if item["licenseStatus"] != "approved":
            print(f"[BLOCKED] {item['id']}: licenseStatus is {item['licenseStatus']!r}, cannot promote")
            return 1
        out_path = mobile_root / item["output"]
        if item["format"] == "svg":
            cand = candidates_dir / f"{item['id']}_opt.svg"
            if cand.exists():
                cand_hash = sha256_file(cand)
                if item["status"] == "approved" and out_path.exists():
                    current_hash = sha256_file(out_path)
                    if cand_hash != current_hash and not args.force:
                        print(
                            f"[PROTECTED] {item['id']}: already approved at {item['output']}; "
                            "refusing overwrite without --force"
                        )
                        return 1
                vr = validate_svg_file(
                    cand,
                    expected_viewbox=item["viewBox"],
                    max_bytes=item["maxBytes"],
                    max_drawables=item["maxDrawables"],
                )
                if not vr.ok:
                    print(f"[FAIL] {item['id']}: candidate failed gate: {'; '.join(vr.errors)}")
                    return 1
                if not out_path.exists() or sha256_file(out_path) != cand_hash:
                    out_path.parent.mkdir(parents=True, exist_ok=True)
                    tmp = out_path.with_suffix(".promote.tmp.svg")
                    tmp.write_bytes(cand.read_bytes())
                    tmp.replace(out_path)
        if not out_path.exists():
            print(f"[FAIL] {item['id']}: output file missing at {item['output']}")
            return 1

        new_hash = sha256_file(out_path)
        prev_hash = item.get("sha256")
        was_approved = item["status"] == "approved"
        item["status"] = "approved"
        item["sha256"] = new_hash
        if not item.get("provenance") or prev_hash != new_hash or args.force:
            item["provenance"] = build_provenance_record(
                item,
                data["styleVersion"],
                mobile_root,
                conversion_steps=_conversion_steps_for(item),
                request_id=f"promote-{item['id']}",
            )
            promoted += 1
            print(f"[PROMOTED] {item['id']} -> {item['output']} (sha256={new_hash[:12]}...)")
        elif was_approved:
            unchanged += 1
            print(f"[UNCHANGED] {item['id']} -> {item['output']} (sha256={new_hash[:12]}...)")

    save_manifest(manifest_path, data)
    print(f"Promoted/stamped {promoted} asset(s), {unchanged} unchanged.")
    return 0


def cmd_validate(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    items = _select_assets(data, args.ids)
    errors = 0

    for item in items:
        out_path = mobile_root / item["output"]
        if not out_path.exists():
            print(f"[FAIL] {item['id']}: missing output {item['output']}")
            errors += 1
            continue
        if item["status"] == "approved" and item.get("sha256"):
            actual_hash = sha256_file(out_path)
            if actual_hash != item["sha256"]:
                print(f"[FAIL] {item['id']}: sha256 mismatch (expected {item['sha256'][:12]}, got {actual_hash[:12]})")
                errors += 1
                continue

        if item["format"] == "svg":
            vr = validate_svg_file(
                out_path,
                expected_viewbox=item["viewBox"],
                max_bytes=item["maxBytes"],
                max_drawables=item["maxDrawables"],
                max_path_commands=int(item.get("maxPathCommands", 12000)),
            )
            if not vr.ok:
                print(f"[FAIL] {item['id']}: {'; '.join(vr.errors)}")
                errors += 1
                continue
            compiler_msg = ""
            if args.with_flutter_compiler:
                ok_c, detail = verify_flutter_vector_compile(out_path, mobile_root)
                if not ok_c:
                    print(f"[FAIL] {item['id']}: {detail}")
                    errors += 1
                    continue
                compiler_msg = f" | flutter:{detail}"
            m = vr.metrics
            print(
                f"[PASS] {item['id']:26} {m.byte_size:6} B | {m.drawable_count:3} shapes | "
                f"{m.path_command_count:4} cmds{compiler_msg}"
            )
        else:
            sz = out_path.stat().st_size
            if sz > int(item["maxBytesPerVariant"]):
                print(f"[FAIL] {item['id']}: {sz} B exceeds {item['maxBytesPerVariant']}")
                errors += 1
                continue
            print(f"[PASS] {item['id']:26} {sz:6} B | raster {item['format'].upper()} {item['densities']}")

    return 1 if errors else 0


def cmd_preview(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    out = Path(args.output) if args.output else (mobile_root / "design_sources/previews/contact_sheet.png")
    only = set(args.ids) if args.ids else None
    built = build_contact_sheet(data, mobile_root, out, only_ids=only)
    print(f"[PREVIEW] Contact sheet saved to {built}")
    return 0


def cmd_registry(args: argparse.Namespace, mobile_root: Path, manifest_path: Path) -> int:
    data = load_manifest(manifest_path)
    errors = write_or_check_registry(
        data,
        mobile_root,
        check_only=args.check,
        fail_on_unused=args.strict_unused,
    )
    _, unused_warnings = audit_asset_usage_and_duplicates(data, mobile_root)
    if not args.strict_unused:
        for warn in unused_warnings:
            print(f"[REGISTRY WARN] {warn}")
    if errors:
        for e in errors:
            print(f"[REGISTRY ERROR] {e}")
        return 1
    mode = "verified up-to-date" if args.check else "generated"
    print(f"[REGISTRY OK] lib/core/assets/app_assets.dart {mode}.")
    return 0


def _parse_ids(raw: str | None) -> list[str] | None:
    if not raw:
        return None
    return [p.strip() for p in raw.split(",") if p.strip()]


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="Hoa Nang School Asset Pipeline CLI")
    p.add_argument("--mobile-root", type=Path, default=None, help="Path to mobile/ root")
    p.add_argument("--manifest", type=Path, default=None, help="Path to asset_manifest.json")
    sub = p.add_subparsers(dest="command", required=True)

    sub.add_parser("inventory", help="List assets and disk/manifest status")

    p_plan = sub.add_parser("plan", help="Show execution plan & cost ceiling")
    p_plan.add_argument("--pilot", action="store_true")
    p_plan.add_argument("--ids", type=str, default=None)
    p_plan.add_argument("--dry-run", action="store_true", default=True)

    p_gen = sub.add_parser("generate", help="Run provider generation into staging candidates/ (safe dry-run default)")
    p_gen.add_argument("--ids", type=str, default=None)
    p_gen.add_argument("--pilot", action="store_true")
    p_gen.add_argument("--dry-run", action="store_true", default=False)
    p_gen.add_argument("--execute", action="store_true", default=False, help="Actually write local candidates")
    p_gen.add_argument("--allow-paid", action="store_true", default=False)
    p_gen.add_argument("--budget-usd", type=float, default=0.0)
    p_gen.add_argument("--resume", action="store_true", default=False)
    p_gen.add_argument("--force", action="store_true", default=False)

    p_vec = sub.add_parser("vectorize", help="Vectorize raster masters using pinned VTracer")
    p_vec.add_argument("--pending", action="store_true")
    p_vec.add_argument("--ids", type=str, default=None)
    p_vec.add_argument("--force", action="store_true", default=False)

    p_opt = sub.add_parser("optimize", help="Optimize SVGs via pinned SVGO + sanitizer")
    p_opt.add_argument("--all", action="store_true")
    p_opt.add_argument("--ids", type=str, default=None)
    p_opt.add_argument("--force", action="store_true", default=False)

    p_den = sub.add_parser("density", help="Generate Flutter multi-density raster variants")
    p_den.add_argument("--all", action="store_true")
    p_den.add_argument("--ids", type=str, default=None)
    p_den.add_argument("--force", action="store_true", default=False)

    p_val = sub.add_parser("validate", help="Validate manifest, SVG security/geometry, and Flutter compiler")
    p_val.add_argument("--all", action="store_true")
    p_val.add_argument("--ids", type=str, default=None)
    p_val.add_argument("--with-flutter-compiler", action="store_true")

    p_pre = sub.add_parser("preview", help="Render Light/Dark QA contact sheet")
    p_pre.add_argument("--all", action="store_true")
    p_pre.add_argument("--ids", type=str, default=None)
    p_pre.add_argument("--output", type=str, default=None)

    p_pro = sub.add_parser("promote", help="Promote validated candidates into assets/ and update SHA-256 + provenance")
    p_pro.add_argument("--approved", action="store_true")
    p_pro.add_argument("--ids", type=str, default=None)
    p_pro.add_argument("--force", action="store_true", default=False)

    p_reg = sub.add_parser("registry", help="Generate or CI-check lib/core/assets/app_assets.dart")
    p_reg.add_argument("--check", action="store_true")
    p_reg.add_argument("--write", action="store_true")
    p_reg.add_argument("--strict-unused", action="store_true", default=False)
    return p


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if hasattr(args, "ids"):
        args.ids = _parse_ids(args.ids)
    m_root = mobile_root_from(args.mobile_root)
    manifest_path = args.manifest or (m_root / "design_sources/asset_manifest.json")

    dispatch = {
        "inventory": cmd_inventory,
        "plan": cmd_plan,
        "generate": cmd_generate,
        "vectorize": cmd_vectorize,
        "optimize": cmd_optimize,
        "density": cmd_density,
        "validate": cmd_validate,
        "preview": cmd_preview,
        "promote": cmd_promote,
        "registry": cmd_registry,
    }
    return dispatch[args.command](args, m_root, manifest_path)


if __name__ == "__main__":
    raise SystemExit(main())
