#!/usr/bin/env python3
"""Automated documentation facts, structural debt, and asset-budget verifier (HN9-017, HN9-020).

Verifies that active repository documentation (`README.md`, `AGENTS.md`,
`docs/operations/MOBILE_PERFORMANCE_BASELINE.md`, `docs/release_readiness/11_EXTERNAL_BLOCKERS.md`,
and optional monorepo `../README.md` / `../AGENTS.md`) matches exact live codebase facts:
- App version (`pubspec.yaml`), Dart SDK floor (`^3.13.7`), and CI Flutter pin (`3.47.9`)
- iOS deployment target (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`) and Android SDK targets (`36` / `24`)
- Feature count, BLoC / Cubit counts (`0` Cubits), page count, and `vi`/`en` ARB key count
- `tools/quality_baseline.json` structural ratchet ceiling (`0` entries, `0` `positional-params`)
- `assets/` file count and byte budget (`<= 6,500,000` bytes) synchronized with `MOBILE_PERFORMANCE_BASELINE.md`
"""

from __future__ import annotations

import argparse
import json
import pathlib
import re
import shutil
import sys
import tempfile
from typing import Any

MAX_ASSET_FILES = 260
MAX_ASSET_BYTES = 6_500_000
MAX_QUALITY_BASELINE_ENTRIES = 0

STALE_ACTIVE_DOC_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("stale Flutter 3.44.4", re.compile(r"Flutter\s+`?3\.44\.4`?")),
    ("stale Flutter 3.47.2", re.compile(r"Flutter\s+`?3\.47\.2`?")),
    ("stale Dart 3.12.2", re.compile(r"Dart\s+`?3\.12\.2`?")),
    ("stale Dart 3.13.4", re.compile(r"Dart\s+`?3\.13\.4`?")),
    ("stale IPHONEOS_DEPLOYMENT_TARGET=13.0", re.compile(r"IPHONEOS_DEPLOYMENT_TARGET\s*=\s*13\.0")),
    ("stale iOS 13+ tree note", re.compile(r"#\s*iOS\s+13\+")),
)


def _read_text(path: pathlib.Path) -> str:
    return path.read_text(encoding="utf-8")


def _parse_pubspec_facts(pubspec_text: str) -> tuple[str, str]:
    ver_match = re.search(r"(?m)^version:\s*([^\s#]+)", pubspec_text)
    sdk_match = re.search(r"(?m)^\s*sdk:\s*['\"]?\^?([0-9]+\.[0-9]+\.[0-9]+)['\"]?", pubspec_text)
    if not ver_match or not sdk_match:
        raise ValueError("pubspec.yaml missing version or environment.sdk floor")
    return ver_match.group(1).strip(), sdk_match.group(1).strip()


def _resolve_workflow_dir(mobile_root: pathlib.Path) -> pathlib.Path | None:
    for candidate in (mobile_root / ".github" / "workflows", mobile_root.parent / ".github" / "workflows"):
        if (candidate / "mobile-quality-gates.yml").is_file():
            return candidate
    return None


def collect_inventory_and_verify(
    mobile_root: pathlib.Path,
    *,
    max_asset_bytes: int = MAX_ASSET_BYTES,
    max_asset_files: int = MAX_ASSET_FILES,
) -> tuple[dict[str, Any], list[str]]:
    errors: list[str] = []
    pubspec_path = mobile_root / "pubspec.yaml"
    if not pubspec_path.is_file():
        return {}, [f"Missing pubspec.yaml at {pubspec_path}"]

    try:
        app_version, dart_floor = _parse_pubspec_facts(_read_text(pubspec_path))
    except ValueError as exc:
        return {}, [str(exc)]

    # 1. Determine pinned Flutter version from workflow (defaulting to 3.47.9 if standalone without workflows)
    flutter_pin = "3.47.9"
    wf_dir = _resolve_workflow_dir(mobile_root)
    if wf_dir is not None:
        wf_text = _read_text(wf_dir / "mobile-quality-gates.yml")
        m = re.search(r"FLUTTER_VERSION:\s*['\"]?([0-9]+\.[0-9]+\.[0-9]+)['\"]?", wf_text)
        if not m:
            m = re.search(r"flutter-version:\s*['\"]?([0-9]+\.[0-9]+\.[0-9]+)['\"]?", wf_text)
        if m:
            flutter_pin = m.group(1)
        else:
            errors.append("mobile-quality-gates.yml missing pinned FLUTTER_VERSION / flutter-version")

    # 2. Verify iOS 15.0 & Android SDK 36/24 configuration files
    podfile = mobile_root / "ios" / "Podfile"
    if podfile.is_file():
        pod_text = _read_text(podfile)
        if not re.search(r"platform\s*:ios,\s*'15\.0'", pod_text):
            errors.append("ios/Podfile must declare platform :ios, '15.0'")
    pbxproj = mobile_root / "ios" / "Runner.xcodeproj" / "project.pbxproj"
    if pbxproj.is_file():
        pbx_text = _read_text(pbxproj)
        targets = set(re.findall(r"IPHONEOS_DEPLOYMENT_TARGET\s*=\s*([0-9.]+);", pbx_text))
        if targets != {"15.0"}:
            errors.append(f"ios/Runner.xcodeproj/project.pbxproj IPHONEOS_DEPLOYMENT_TARGET mismatch: {sorted(targets)}")

    gradle_kts = mobile_root / "android" / "app" / "build.gradle.kts"
    if gradle_kts.is_file():
        g_text = _read_text(gradle_kts)
        if not re.search(r"compileSdk\s*=\s*(?:36\b|flutter\.compileSdkVersion\b)", g_text) or not re.search(
            r"targetSdk\s*=\s*(?:36\b|flutter\.targetSdkVersion\b)", g_text
        ):
            errors.append(
                "android/app/build.gradle.kts must keep compileSdk/targetSdk = 36 or flutter.{compile,target}SdkVersion"
            )
        if not re.search(r"minSdk\s*=\s*(?:24\b|flutter\.minSdkVersion\b)", g_text):
            errors.append("android/app/build.gradle.kts must keep minSdk = 24 or flutter.minSdkVersion")

    # 3. Live Dart source inventory
    features_dir = mobile_root / "lib" / "features"
    features = sorted(p.name for p in features_dir.iterdir() if p.is_dir()) if features_dir.is_dir() else []
    lib_dart_files = sorted((mobile_root / "lib").rglob("*.dart")) if (mobile_root / "lib").is_dir() else []
    bloc_classes = 0
    cubit_classes = 0
    for dart_file in lib_dart_files:
        src = _read_text(dart_file)
        bloc_classes += len(re.findall(r"\bclass\s+\w+\s+extends\s+Bloc<", src))
        cubit_classes += len(re.findall(r"\bclass\s+\w+\s+extends\s+Cubit<", src))
    page_files = [p for p in lib_dart_files if p.name.endswith("_page.dart")]

    if cubit_classes != 0:
        errors.append(f"Zero-Cubit invariant violated: found {cubit_classes} Cubit classes")

    # 4. L10n ARB parity
    vi_arb_path = mobile_root / "lib" / "l10n" / "arb" / "app_vi.arb"
    en_arb_path = mobile_root / "lib" / "l10n" / "arb" / "app_en.arb"
    vi_keys = 0
    en_keys = 0
    if vi_arb_path.is_file() and en_arb_path.is_file():
        vi_data = json.loads(_read_text(vi_arb_path))
        en_data = json.loads(_read_text(en_arb_path))
        vi_key_set = {k for k in vi_data if not k.startswith("@")}
        en_key_set = {k for k in en_data if not k.startswith("@")}
        vi_keys = len(vi_key_set)
        en_keys = len(en_key_set)
        if vi_key_set != en_key_set:
            errors.append(f"ARB key set mismatch: vi={vi_keys}, en={en_keys}")
    else:
        errors.append("Missing lib/l10n/arb/app_vi.arb or app_en.arb")

    # 5. Structural quality_baseline.json ratchet verification
    qb_path = mobile_root / "tools" / "quality_baseline.json"
    qb_entries_count = 0
    qb_positional_count = 0
    if qb_path.is_file():
        qb_json = json.loads(_read_text(qb_path))
        entries = qb_json.get("entries", {})
        qb_entries_count = len(entries)
        if isinstance(entries, dict):
            qb_positional_count = sum(1 for k in entries if str(k).startswith("positional-params::"))
        else:
            qb_positional_count = sum(
                1 for e in entries if isinstance(e, dict) and e.get("metric") == "positional-params"
            )
        if qb_entries_count > MAX_QUALITY_BASELINE_ENTRIES:
            errors.append(
                f"tools/quality_baseline.json entries={qb_entries_count} exceeds ceiling {MAX_QUALITY_BASELINE_ENTRIES}"
            )
        if qb_positional_count != 0:
            errors.append(f"tools/quality_baseline.json still contains {qb_positional_count} positional-params entries")
    else:
        errors.append("Missing tools/quality_baseline.json")

    # 6. Asset tree budget & exact inventory
    assets_dir = mobile_root / "assets"
    asset_files = (
        sorted(p for p in assets_dir.rglob("*") if p.is_file() and not p.name.startswith("."))
        if assets_dir.is_dir()
        else []
    )
    asset_file_count = len(asset_files)
    asset_byte_count = sum(p.stat().st_size for p in asset_files)
    if asset_file_count > max_asset_files:
        errors.append(f"assets/ file count {asset_file_count} exceeds budget {max_asset_files}")
    if asset_byte_count > max_asset_bytes:
        errors.append(f"assets/ total bytes {asset_byte_count:,} exceeds budget {max_asset_bytes:,}")

    # 7. Cross-check active documentation files
    readme_path = mobile_root / "README.md"
    agents_path = mobile_root / "AGENTS.md"
    perf_path = mobile_root / "docs" / "operations" / "MOBILE_PERFORMANCE_BASELINE.md"
    blockers_path = mobile_root / "docs" / "release_readiness" / "11_EXTERNAL_BLOCKERS.md"

    for req_doc in (readme_path, agents_path, perf_path, blockers_path):
        if not req_doc.is_file():
            errors.append(f"Required documentation file missing: {req_doc.relative_to(mobile_root)}")

    active_docs = [p for p in (readme_path, agents_path, perf_path, blockers_path) if p.is_file()]
    parent_agents = mobile_root.parent / "AGENTS.md"
    parent_readme = mobile_root.parent / "README.md"
    if parent_agents.is_file() and "mobile/AGENTS.md" in _read_text(parent_agents):
        active_docs.append(parent_agents)
    if parent_readme.is_file() and "mobile/README.md" in _read_text(parent_readme):
        active_docs.append(parent_readme)

    for doc in active_docs:
        txt = _read_text(doc)
        rel_label = str(doc.relative_to(mobile_root)) if doc.is_relative_to(mobile_root) else f"../{doc.name}"
        for pattern_label, pattern in STALE_ACTIVE_DOC_PATTERNS:
            if pattern.search(txt):
                errors.append(f"{rel_label} contains {pattern_label}")

    if readme_path.is_file():
        r_txt = _read_text(readme_path)
        expected_arb_str = f"`{vi_keys:,}` khóa `vi`/`en`"
        if expected_arb_str not in r_txt:
            errors.append(f"README.md ARB key count drift: expected {expected_arb_str}")
        expected_scale = f"**{len(features)} features**, **{bloc_classes} BLoCs / 0 Cubits**"
        if expected_scale not in r_txt:
            errors.append(f"README.md feature/BLoC inventory drift: expected '{expected_scale}'")
        expected_pages = f"**{len(page_files)} pages**"
        if expected_pages not in r_txt:
            errors.append(f"README.md page count drift: expected '{expected_pages}'")
        if f"Flutter `{flutter_pin}`" not in r_txt or f"Dart `{dart_floor}`" not in r_txt:
            errors.append(f"README.md toolchain drift: expected Flutter `{flutter_pin}` and Dart `{dart_floor}`")
        if "IPHONEOS_DEPLOYMENT_TARGET=15.0" not in r_txt:
            errors.append("README.md must document IPHONEOS_DEPLOYMENT_TARGET=15.0")

    if agents_path.is_file():
        a_txt = _read_text(agents_path)
        if f"Flutter `{flutter_pin}` / Dart `{dart_floor}`" not in a_txt:
            errors.append(f"AGENTS.md header drift: expected Flutter `{flutter_pin}` / Dart `{dart_floor}`")

    if perf_path.is_file():
        p_txt = _read_text(perf_path)
        if f"`{app_version}`" not in p_txt or f"Flutter `{flutter_pin}`" not in p_txt:
            errors.append(
                f"MOBILE_PERFORMANCE_BASELINE.md version/toolchain drift: expected `{app_version}` and Flutter `{flutter_pin}`"
            )
        expected_asset_hdr = f"(`{asset_file_count}` tệp — `{asset_byte_count:,} B`"
        if expected_asset_hdr not in p_txt:
            errors.append(
                f"MOBILE_PERFORMANCE_BASELINE.md asset header drift: expected {expected_asset_hdr}"
            )

    if blockers_path.is_file():
        b_txt = _read_text(blockers_path)
        if f"`{app_version}`" not in b_txt:
            errors.append(f"11_EXTERNAL_BLOCKERS.md version drift: expected `{app_version}`")

    facts: dict[str, Any] = {
        "app_version": app_version,
        "flutter_version": flutter_pin,
        "dart_sdk_floor": dart_floor,
        "ios_deployment_target": "15.0",
        "features_count": len(features),
        "bloc_classes": bloc_classes,
        "cubit_classes": cubit_classes,
        "page_files": len(page_files),
        "arb_keys_vi": vi_keys,
        "arb_keys_en": en_keys,
        "quality_baseline_entries": qb_entries_count,
        "quality_baseline_positional_params": qb_positional_count,
        "asset_files": asset_file_count,
        "asset_bytes": asset_byte_count,
        "asset_bytes_budget": max_asset_bytes,
    }
    return facts, errors


def _build_fixture(root: pathlib.Path) -> pathlib.Path:
    mobile = root / "mobile"
    (mobile / "lib" / "features" / "auth").mkdir(parents=True)
    (mobile / "lib" / "l10n" / "arb").mkdir(parents=True)
    (mobile / "tools").mkdir(parents=True)
    (mobile / "assets" / "kit").mkdir(parents=True)
    (mobile / "ios" / "Runner.xcodeproj").mkdir(parents=True)
    (mobile / "android" / "app").mkdir(parents=True)
    (mobile / "docs" / "operations").mkdir(parents=True)
    (mobile / "docs" / "release_readiness").mkdir(parents=True)
    (root / ".github" / "workflows").mkdir(parents=True)

    (mobile / "pubspec.yaml").write_text(
        "name: school_mobile\nversion: 0.2.5+7\nenvironment:\n  sdk: ^3.13.7\n",
        encoding="utf-8",
    )
    (root / ".github" / "workflows" / "mobile-quality-gates.yml").write_text(
        "env:\n  FLUTTER_VERSION: '3.47.9'\n",
        encoding="utf-8",
    )
    (mobile / "ios" / "Podfile").write_text("platform :ios, '15.0'\n", encoding="utf-8")
    (mobile / "ios" / "Runner.xcodeproj" / "project.pbxproj").write_text(
        "IPHONEOS_DEPLOYMENT_TARGET = 15.0;\n",
        encoding="utf-8",
    )
    (mobile / "android" / "app" / "build.gradle.kts").write_text(
        "android { compileSdk = 36\n defaultConfig { minSdk = 24\n targetSdk = 36 } }\n",
        encoding="utf-8",
    )
    (mobile / "lib" / "features" / "auth" / "auth_bloc.dart").write_text(
        "class AuthBloc extends Bloc<AuthEvent, AuthState> {}\n",
        encoding="utf-8",
    )
    (mobile / "lib" / "features" / "auth" / "login_page.dart").write_text(
        "class LoginPage {}\n",
        encoding="utf-8",
    )
    arb = json.dumps({"@@locale": "vi", "appName": "Kindexa", "login": "Đăng nhập"})
    (mobile / "lib" / "l10n" / "arb" / "app_vi.arb").write_text(arb, encoding="utf-8")
    (mobile / "lib" / "l10n" / "arb" / "app_en.arb").write_text(arb, encoding="utf-8")
    (mobile / "tools" / "quality_baseline.json").write_text(
        json.dumps({"version": 2, "entries": {}}),
        encoding="utf-8",
    )
    (mobile / "assets" / "kit" / "icon.png").write_bytes(b"1234567890")
    (mobile / "README.md").write_text(
        "Flutter `3.47.9`, Dart `3.13.7`, `IPHONEOS_DEPLOYMENT_TARGET=15.0`, "
        "`2` khóa `vi`/`en`, **1 features**, **1 BLoCs / 0 Cubits**, **1 pages**.\n",
        encoding="utf-8",
    )
    (mobile / "AGENTS.md").write_text(
        "# AGENTS.md — Kindexa Mobile (Flutter `3.47.9` / Dart `3.13.7`)\n",
        encoding="utf-8",
    )
    (mobile / "docs" / "operations" / "MOBILE_PERFORMANCE_BASELINE.md").write_text(
        "- Phiên bản: `0.2.5+7` (Toolchain: Flutter `3.47.9`)\n"
        "### 1.2. Kiểm kê Chi tiết Cây Tài nguyên `assets/` (`1` tệp — `10 B` / `0.00 MiB`)\n",
        encoding="utf-8",
    )
    (mobile / "docs" / "release_readiness" / "11_EXTERNAL_BLOCKERS.md").write_text(
        "Dự án: Kindexa (`school_mobile` `0.2.5+7`)\n",
        encoding="utf-8",
    )
    return mobile


def run_self_test() -> int:
    tmp = pathlib.Path(tempfile.mkdtemp(prefix="verify_doc_inv_"))
    try:
        mobile = _build_fixture(tmp)
        _, errs = collect_inventory_and_verify(mobile)
        if errs:
            print(f"[SELF-TEST FAIL] Valid fixture failed: {errs}", file=sys.stderr)
            return 1

        # Case 1: Stale Flutter version in README
        orig_readme = _read_text(mobile / "README.md")
        (mobile / "README.md").write_text(orig_readme.replace("3.47.9", "3.44.4"), encoding="utf-8")
        _, errs = collect_inventory_and_verify(mobile)
        if not any("3.44.4" in e for e in errs):
            print("[SELF-TEST FAIL] Expected stale Flutter 3.44.4 failure", file=sys.stderr)
            return 1
        (mobile / "README.md").write_text(orig_readme, encoding="utf-8")

        # Case 2: ARB key drift
        (mobile / "README.md").write_text(orig_readme.replace("`2` khóa", "`99` khóa"), encoding="utf-8")
        _, errs = collect_inventory_and_verify(mobile)
        if not any("ARB key count drift" in e for e in errs):
            print("[SELF-TEST FAIL] Expected ARB key drift failure", file=sys.stderr)
            return 1
        (mobile / "README.md").write_text(orig_readme, encoding="utf-8")

        # Case 3: Asset budget exceeded
        _, errs = collect_inventory_and_verify(mobile, max_asset_bytes=5)
        if not any("exceeds budget" in e for e in errs):
            print("[SELF-TEST FAIL] Expected asset byte budget failure", file=sys.stderr)
            return 1

        # Case 4: positional-params regression in quality_baseline.json
        (mobile / "tools" / "quality_baseline.json").write_text(
            json.dumps({"version": 2, "entries": {"positional-params::x.dart::_f": 4}}),
            encoding="utf-8",
        )
        _, errs = collect_inventory_and_verify(mobile)
        if not any("positional-params" in e for e in errs):
            print("[SELF-TEST FAIL] Expected positional-params regression failure", file=sys.stderr)
            return 1

        print("[verify_doc_inventory] self-test PASS (1 valid + 4 drift/budget regression cases verified).")
        return 0
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Kindexa documentation inventory & asset budget.")
    parser.add_argument("--root", default=".", help="Mobile root directory (defaults to current working directory).")
    parser.add_argument("--self-test", action="store_true", help="Run built-in unit self-tests.")
    parser.add_argument("--json-out", help="Optional path to write JSON facts summary.")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    mobile_root = pathlib.Path(args.root).resolve()
    facts, errors = collect_inventory_and_verify(mobile_root)
    if args.json_out:
        out_path = pathlib.Path(args.json_out)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps({"facts": facts, "errors": errors}, indent=2) + "\n", encoding="utf-8")

    if errors:
        print("[verify_doc_inventory] FAIL:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(
        "[verify_doc_inventory] PASS — "
        f"v{facts['app_version']}, Flutter {facts['flutter_version']} / Dart {facts['dart_sdk_floor']}, "
        f"iOS {facts['ios_deployment_target']}, {facts['features_count']} features, "
        f"{facts['bloc_classes']} BLoCs / {facts['cubit_classes']} Cubits, {facts['page_files']} pages, "
        f"{facts['arb_keys_vi']:,} vi/en ARB keys, quality_baseline={facts['quality_baseline_entries']} "
        f"(positional-params={facts['quality_baseline_positional_params']}), "
        f"assets={facts['asset_files']} files ({facts['asset_bytes']:,} / {facts['asset_bytes_budget']:,} B)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
