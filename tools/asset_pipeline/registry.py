"""Generate and verify mobile/lib/core/assets/app_assets.dart from approved manifest entries."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any

from manifest import sha256_file


def _snake_to_camel(name: str) -> str:
    parts = name.split("_")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


def render_app_assets_dart(manifest_data: dict[str, Any]) -> str:
    """Build deterministic Dart source for lib/core/assets/app_assets.dart."""
    approved = [
        item
        for item in manifest_data["assets"]
        if item["status"] == "approved" and item["licenseStatus"] == "approved"
    ]
    approved.sort(key=lambda x: x["id"])

    lines = [
        "// GENERATED CODE - DO NOT MODIFY BY HAND.",
        "// Sinh tự động từ mobile/design_sources/asset_manifest.json bởi tools/asset_pipeline/registry.py.",
        "// Chỉ chứa các tài nguyên đã đạt QA (status=approved, licenseStatus=approved).",
        "",
        "/// Khai báo tập trung đường dẫn tài nguyên SVG và ảnh raster của Hoa Nắng School.",
        "abstract final class AppAssets {",
    ]

    for item in approved:
        const_name = _snake_to_camel(item["id"])
        output = item["output"]
        lines.append(f"  static const String {const_name} = '{output}';")

    lines.append("")
    lines.append("  /// Danh sách toàn bộ đường dẫn tài nguyên đã duyệt dùng cho kiểm thử nạp gói.")
    lines.append("  static const List<String> allApproved = [")
    for item in approved:
        const_name = _snake_to_camel(item["id"])
        lines.append(f"    {const_name},")
    lines.append("  ];")
    lines.append("}")
    lines.append("")
    return "\n".join(lines)


def check_pubspec_assets(manifest_data: dict[str, Any], mobile_root: Path) -> list[str]:
    """Verify pubspec.yaml declares every approved asset directory and never bundles design_sources/."""
    errors: list[str] = []
    pubspec_path = mobile_root / "pubspec.yaml"
    text = pubspec_path.read_text(encoding="utf-8")

    # Parse simple `    - assets/...` lines under flutter.assets.
    declared = set(re.findall(r"^\s*-\s+(assets/[^\s#]+)", text, flags=re.MULTILINE))
    forbidden = re.findall(r"^\s*-\s+((?:design_sources|tools|docs)/[^\s#]+)", text, flags=re.MULTILINE)
    for bad in forbidden:
        errors.append(f"pubspec.yaml must NOT bundle non-runtime directory: {bad}")

    approved = [
        item
        for item in manifest_data["assets"]
        if item["status"] == "approved" and item["licenseStatus"] == "approved"
    ]
    for item in approved:
        out_rel = item["output"]
        parent_dir = Path(out_rel).parent.as_posix() + "/"
        if out_rel not in declared and parent_dir not in declared:
            errors.append(f"pubspec.yaml missing asset declaration for {out_rel} (add '{parent_dir}')")
        full = mobile_root / out_rel
        if not full.exists():
            errors.append(f"Approved asset missing on disk: {out_rel}")
        elif item.get("sha256") and sha256_file(full) != item["sha256"]:
            errors.append(f"SHA-256 mismatch for {out_rel}: manifest={item['sha256'][:12]} disk={sha256_file(full)[:12]}")

    return errors


def audit_asset_usage_and_duplicates(manifest_data: dict[str, Any], mobile_root: Path) -> tuple[list[str], list[str]]:
    """Detect duplicate SHA-256 content across approved assets and unused AppAssets constants in lib/."""
    errors: list[str] = []
    warnings: list[str] = []

    approved = [
        item
        for item in manifest_data["assets"]
        if item["status"] == "approved" and item["licenseStatus"] == "approved"
    ]

    # 1. Duplicate byte-hash check across distinct assets.
    by_hash: dict[str, list[str]] = {}
    for item in approved:
        digest = item.get("sha256")
        if digest:
            by_hash.setdefault(digest, []).append(item["id"])
    for digest, ids in by_hash.items():
        if len(ids) > 1:
            errors.append(f"Duplicate identical asset content (sha256={digest[:12]}): {', '.join(ids)}")

    # 2. Scan lib/ (excluding generated app_assets.dart) for references to AppAssets.<const>.
    lib_dir = mobile_root / "lib"
    if lib_dir.exists():
        app_assets_file = (lib_dir / "core/assets/app_assets.dart").resolve()
        corpus_chunks: list[str] = []
        for dart_file in lib_dir.rglob("*.dart"):
            if dart_file.resolve() == app_assets_file:
                continue
            corpus_chunks.append(dart_file.read_text(encoding="utf-8"))
        corpus = "\n".join(corpus_chunks)
        for item in approved:
            const_name = _snake_to_camel(item["id"])
            if f"AppAssets.{const_name}" not in corpus:
                warnings.append(f"Unused approved asset in lib/: AppAssets.{const_name} ({item['output']})")

    return errors, warnings


def write_or_check_registry(
    manifest_data: dict[str, Any],
    mobile_root: Path,
    *,
    check_only: bool,
    fail_on_unused: bool = False,
) -> list[str]:
    """Write lib/core/assets/app_assets.dart or verify it is completely up-to-date (CI mode)."""
    target = mobile_root / "lib/core/assets/app_assets.dart"
    expected = render_app_assets_dart(manifest_data)
    errors = check_pubspec_assets(manifest_data, mobile_root)
    dup_errors, unused_warnings = audit_asset_usage_and_duplicates(manifest_data, mobile_root)
    errors.extend(dup_errors)
    if fail_on_unused:
        errors.extend(unused_warnings)

    if check_only:
        if not target.exists():
            errors.append(f"Missing generated registry: {target.relative_to(mobile_root)}")
        else:
            actual = target.read_text(encoding="utf-8")
            if actual != expected:
                errors.append(
                    "lib/core/assets/app_assets.dart is out of sync with asset_manifest.json "
                    "(run: python tools/asset_pipeline/cli.py registry --write)"
                )
        return errors

    target.parent.mkdir(parents=True, exist_ok=True)
    tmp = target.with_suffix(".dart.tmp")
    tmp.write_text(expected, encoding="utf-8")
    tmp.replace(target)
    return errors
