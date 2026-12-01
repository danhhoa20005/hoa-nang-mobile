"""Comprehensive security, geometry, provider, VTracer, SVGO, density, and CLI tests for asset_pipeline."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest
from PIL import Image, ImageDraw

PIPELINE_DIR = Path(__file__).resolve().parents[1]
if str(PIPELINE_DIR) not in sys.path:
    sys.path.insert(0, str(PIPELINE_DIR))

from cli import main as cli_main
from generate_density import generate_density_variants
from manifest import ManifestValidationError, validate_manifest_data
from optimize_svg import optimize_svg_file
from providers.base import ProviderBlockedError, ProviderBudgetError, ProviderRequest
from providers.gemini_image import GeminiImageProvider
from providers.local_vector import LocalVectorProvider
from providers.recraft_vector import RecraftVectorProvider
from registry import render_app_assets_dart
from validate_svg import validate_svg_bytes
from vectorize import VectorizeOptions, vectorize_raster_to_svg


def _valid_svg() -> bytes:
    return (
        b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">'
        b'<rect x="6" y="6" width="36" height="36" rx="8" fill="#0E9476"/>'
        b'<path d="M16 24L22 30L33 18" stroke="#FFFFFF" stroke-width="3" stroke-linecap="round"/>'
        b"</svg>"
    )


# --- A03 & A04: SVG Security & Geometry Gate ---


def test_a03_valid_pure_svg_passes():
    res = validate_svg_bytes(_valid_svg(), expected_viewbox=[0, 0, 48, 48], max_bytes=4096, max_drawables=10)
    assert res.ok, res.errors
    assert res.metrics is not None
    assert res.metrics.drawable_count == 2
    assert res.metrics.view_box == (0.0, 0.0, 48.0, 48.0)


@pytest.mark.parametrize(
    ("name", "payload"),
    [
        ("script_tag", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><script>alert(1)</script><rect width="10" height="10"/></svg>'),
        ("embedded_png_image", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><image href="data:image/png;base64,iVBORw0KGgo="/></svg>'),
        ("foreign_object", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><foreignObject><div/></foreignObject></svg>'),
        ("event_handler", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="10" height="10" onload="alert(1)"/></svg>'),
        ("external_url", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="10" height="10" fill="url(https://evil.test/x.svg#a)"/></svg>'),
        ("dtd_xxe", b'<!DOCTYPE svg [<!ENTITY xxe SYSTEM "file:///etc/passwd">]><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="10" height="10"/></svg>'),
        ("text_node", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><text x="2" y="10">Hi</text></svg>'),
        ("smil_animate", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="10" height="10"><animate attributeName="x" to="5"/></rect></svg>'),
        ("binary_png_masquerade", b"\x89PNG\r\n\x1a\nfake-png-bytes"),
        ("nan_coord", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><circle cx="NaN" cy="12" r="5"/></svg>'),
        ("broken_internal_ref", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="10" height="10" fill="url(#missing)"/></svg>'),
        ("blank_svg", b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"></svg>'),
        ("xml_stylesheet_pi", b'<?xml-stylesheet type="text/css" href="https://evil.test/x.css"?><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="10" height="10"/></svg>'),
        ("zero_svg_width", b'<svg xmlns="http://www.w3.org/2000/svg" width="0" height="24" viewBox="0 0 24 24"><rect width="10" height="10"/></svg>'),
        ("negative_svg_height", b'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="-10" viewBox="0 0 24 24"><rect width="10" height="10"/></svg>'),
    ],
)
def test_a03_rejects_malicious_or_invalid_svg_fixtures(name: str, payload: bytes):
    res = validate_svg_bytes(payload)
    assert not res.ok, f"Fixture {name} should have been rejected"


def test_a03_rejects_oversize_and_deep_recursion():
    huge = b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">' + (b" " * (520 * 1024)) + b"</svg>"
    assert not validate_svg_bytes(huge).ok

    nested = (
        b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        + (b"<g>" * 30)
        + b'<rect width="4" height="4"/>'
        + (b"</g>" * 30)
        + b"</svg>"
    )
    res = validate_svg_bytes(nested)
    assert not res.ok
    assert any("depth" in e.lower() for e in res.errors)


def test_a04_rejects_viewbox_aspect_mismatch():
    res = validate_svg_bytes(_valid_svg(), expected_viewbox=[0, 0, 256, 128])
    assert not res.ok
    assert any("aspect ratio" in e.lower() for e in res.errors)


# --- A02 & A09: Manifest schema validation ---


def test_a02_manifest_rejects_traversal_duplicates_and_unlicensed_approved():
    base = {
        "schemaVersion": 1,
        "styleVersion": "hoa-nang-flat-v1",
        "assets": [
            {
                "id": "feature_attendance",
                "category": "feature_icon",
                "output": "assets/icons/features/attendance.svg",
                "logicalSize": [48, 48],
                "viewBox": [0, 0, 48, 48],
                "format": "svg",
                "colorMode": "multicolor",
                "maxBytes": 10240,
                "maxDrawables": 30,
                "status": "approved",
                "licenseStatus": "approved",
                "sha256": "abc",
            }
        ],
    }
    assert validate_manifest_data(base) == []

    # Unlicensed approved asset must fail
    bad_lic = json.loads(json.dumps(base))
    bad_lic["assets"][0]["licenseStatus"] = "pending"
    with pytest.raises(ManifestValidationError):
        validate_manifest_data(bad_lic)

    # Path traversal must fail
    bad_path = json.loads(json.dumps(base))
    bad_path["assets"][0]["output"] = "assets/../../etc/passwd.svg"
    with pytest.raises(ManifestValidationError):
        validate_manifest_data(bad_path)

    # Duplicate id must fail
    dup = json.loads(json.dumps(base))
    dup["assets"].append(dict(dup["assets"][0], output="assets/icons/features/other.svg"))
    with pytest.raises(ManifestValidationError):
        validate_manifest_data(dup)

    # Secret keys inside provenance must fail
    bad_prov = json.loads(json.dumps(base))
    bad_prov["assets"][0]["provenance"] = {"apiKey": "never-store"}
    with pytest.raises(ManifestValidationError):
        validate_manifest_data(bad_prov)


# --- A01 & A14: Providers, Dry-Run, Budget & Blocked Guards ---


def test_a01_a14_providers_enforce_dry_run_budget_and_capabilities(tmp_path: Path, monkeypatch: pytest.MonkeyPatch):
    monkeypatch.delenv("GEMINI_API_KEY", raising=False)
    monkeypatch.delenv("RECRAFT_API_TOKEN", raising=False)

    gemini = GeminiImageProvider()
    assert gemini.capabilities().raster and not gemini.capabilities().native_svg
    # Must refuse fake SVG request
    with pytest.raises(ValueError):
        gemini.generate(
            ProviderRequest(asset_id="x", prompt="p", requested_format="svg", aspect_ratio="1:1", model=""),
            tmp_path,
        )
    # Dry-run succeeds with 0 network calls
    dry = gemini.generate(
        ProviderRequest(asset_id="x", prompt="p", requested_format="png", aspect_ratio="1:1", model="", dry_run=True),
        tmp_path,
    )
    assert dry.dry_run and dry.local_path is None
    # Paid call without --allow-paid blocks
    with pytest.raises(ProviderBlockedError):
        gemini.generate(
            ProviderRequest(asset_id="x", prompt="p", requested_format="png", aspect_ratio="1:1", model="", dry_run=False, allow_paid=False),
            tmp_path,
        )
    # Paid call exceeding budget raises ProviderBudgetError
    with pytest.raises(ProviderBudgetError):
        gemini.generate(
            ProviderRequest(
                asset_id="x",
                prompt="p",
                requested_format="png",
                aspect_ratio="1:1",
                model="",
                dry_run=False,
                allow_paid=True,
                budget_remaining_usd=0.01,
            ),
            tmp_path,
        )

    recraft = RecraftVectorProvider()
    assert recraft.capabilities().native_svg and not recraft.capabilities().raster
    with pytest.raises(ProviderBlockedError):
        recraft.generate(
            ProviderRequest(
                asset_id="x",
                prompt="p",
                requested_format="svg",
                aspect_ratio="1:1",
                model="",
                dry_run=False,
                allow_paid=True,
                budget_remaining_usd=1.0,
            ),
            tmp_path,
        )


# --- VTracer + SVGO Real Roundtrip ---


def test_real_vtracer_and_svgo_preserve_viewbox_and_pass_sanitizer(tmp_path: Path):
    # Create a clean flat synthetic sun PNG on white background
    src_png = tmp_path / "flat_sun.png"
    img = Image.new("RGB", (256, 256), (255, 255, 255))
    d = ImageDraw.Draw(img)
    d.ellipse([48, 48, 208, 208], fill=(255, 200, 87))
    d.ellipse([92, 102, 110, 120], fill=(24, 35, 55))
    d.ellipse([146, 102, 164, 120], fill=(24, 35, 55))
    img.save(src_png)

    traced_svg = tmp_path / "traced.svg"
    vectorize_raster_to_svg(
        src_png,
        traced_svg,
        options=VectorizeOptions(target_viewbox=(0, 0, 128, 128), work_size=(256, 256), quantize_colors=6),
    )
    assert traced_svg.exists()

    opt_svg = tmp_path / "opt.svg"
    opt = optimize_svg_file(traced_svg, opt_svg, expected_viewbox=[0, 0, 128, 128], max_bytes=35 * 1024, max_drawables=120)
    assert opt.ok, opt.errors
    assert opt.bytes_after > 0


def test_svgo_preserves_viewbox_and_internal_gradient_references(tmp_path: Path):
    src = tmp_path / "grad.svg"
    src.write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">'
        "<defs>"
        '<linearGradient id="sunGrad" x1="0" y1="0" x2="48" y2="48" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#FFE082"/>'
        '<stop offset="1" stop-color="#F69A3D"/>'
        "</linearGradient>"
        "</defs>"
        '<circle cx="24" cy="24" r="16" fill="url(#sunGrad)"/>'
        "</svg>",
        encoding="utf-8",
    )
    dst = tmp_path / "grad_opt.svg"
    opt = optimize_svg_file(src, dst, expected_viewbox=[0, 0, 48, 48], max_bytes=4096, max_drawables=10)
    assert opt.ok, opt.errors
    out_text = dst.read_text(encoding="utf-8")
    assert 'viewBox="0 0 48 48"' in out_text
    assert "url(#" in out_text
    assert validate_svg_bytes(dst.read_bytes(), expected_viewbox=[0, 0, 48, 48]).ok


# --- A08: Multi-density raster generator ---


def test_a08_density_generates_variants_and_blocks_upscaling(tmp_path: Path):
    master = tmp_path / "banner_master.png"
    Image.new("RGB", (1080, 480), (190, 228, 255)).save(master)
    base_out = tmp_path / "assets/images/banner.webp"

    reports = generate_density_variants(
        master,
        base_out,
        logical_size=(360, 160),
        densities=[1.0, 2.0, 3.0],
        fmt="webp",
    )
    assert [r.density for r in reports] == [1.0, 2.0, 3.0]
    assert (tmp_path / "assets/images/banner.webp").exists()
    assert (tmp_path / "assets/images/2.0x/banner.webp").exists()
    assert (tmp_path / "assets/images/3.0x/banner.webp").exists()

    # Requesting 4.0x (1440x640) on 1080x480 master MUST fail (no artificial upscaling)
    with pytest.raises(ValueError, match="upscaling"):
        generate_density_variants(master, base_out, logical_size=(360, 160), densities=[1.0, 4.0], fmt="webp")


# --- A09: Registry deterministic generation & LocalVectorProvider ---


def test_a09_local_vector_and_registry_codegen(tmp_path: Path):
    prov = LocalVectorProvider()
    res = prov.generate(
        ProviderRequest(
            asset_id="feature_attendance",
            prompt="",
            requested_format="svg",
            aspect_ratio="1:1",
            model="",
            dry_run=False,
        ),
        tmp_path,
    )
    assert res.local_path is not None and res.local_path.exists()
    vr = validate_svg_bytes(res.local_path.read_bytes(), expected_viewbox=[0, 0, 48, 48], max_bytes=10240, max_drawables=30)
    assert vr.ok, vr.errors

    manifest = {
        "schemaVersion": 1,
        "styleVersion": "hoa-nang-flat-v1",
        "assets": [
            {
                "id": "feature_attendance",
                "category": "feature_icon",
                "output": "assets/icons/features/attendance.svg",
                "logicalSize": [48, 48],
                "viewBox": [0, 0, 48, 48],
                "format": "svg",
                "colorMode": "multicolor",
                "maxBytes": 10240,
                "maxDrawables": 30,
                "status": "approved",
                "licenseStatus": "approved",
                "sha256": "deadbeef",
            }
        ],
    }
    dart_src = render_app_assets_dart(manifest)
    assert "// GENERATED CODE - DO NOT MODIFY BY HAND." in dart_src
    assert "static const String featureAttendance = 'assets/icons/features/attendance.svg';" in dart_src


def test_a14_cli_plan_dry_run_end_to_end(tmp_path: Path):
    manifest_path = tmp_path / "design_sources/asset_manifest.json"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        json.dumps(
            {
                "schemaVersion": 1,
                "styleVersion": "hoa-nang-flat-v1",
                "assets": [
                    {
                        "id": "feature_attendance",
                        "category": "feature_icon",
                        "output": "assets/icons/features/attendance.svg",
                        "logicalSize": [48, 48],
                        "viewBox": [0, 0, 48, 48],
                        "format": "svg",
                        "colorMode": "multicolor",
                        "provider": "local-vector",
                        "maxBytes": 10240,
                        "maxDrawables": 30,
                        "status": "planned",
                        "licenseStatus": "approved",
                        "pilot": True,
                        "sha256": None,
                    }
                ],
            }
        ),
        encoding="utf-8",
    )
    rc = cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "plan", "--pilot", "--dry-run"])
    assert rc == 0


def test_a14_cli_default_dry_run_cache_resume_and_overwrite_guard(tmp_path: Path, capsys: pytest.CaptureFixture[str]):
    (tmp_path / "pubspec.yaml").write_text(
        "name: test_app\nflutter:\n  assets:\n    - assets/icons/features/\n",
        encoding="utf-8",
    )
    (tmp_path / "lib/ui").mkdir(parents=True, exist_ok=True)
    (tmp_path / "lib/ui/home.dart").write_text("const x = AppAssets.featureAttendance;\n", encoding="utf-8")

    manifest_path = tmp_path / "design_sources/asset_manifest.json"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        json.dumps(
            {
                "schemaVersion": 1,
                "styleVersion": "hoa-nang-flat-v1",
                "assets": [
                    {
                        "id": "feature_attendance",
                        "category": "feature_icon",
                        "output": "assets/icons/features/attendance.svg",
                        "logicalSize": [48, 48],
                        "viewBox": [0, 0, 48, 48],
                        "format": "svg",
                        "colorMode": "multicolor",
                        "provider": "local-vector",
                        "maxBytes": 10240,
                        "maxDrawables": 30,
                        "status": "planned",
                        "licenseStatus": "approved",
                        "pilot": True,
                        "sha256": None,
                    }
                ],
            }
        ),
        encoding="utf-8",
    )

    # 1. `generate` without --execute MUST default to dry-run (writes zero files).
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "generate"]) == 0
    assert not (tmp_path / "design_sources/candidates/feature_attendance_c0.svg").exists()

    # 2. `generate --execute` writes candidate + checkpoint; `--resume` skips cleanly.
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "generate", "--execute"]) == 0
    assert (tmp_path / "design_sources/candidates/feature_attendance_c0.svg").exists()
    capsys.readouterr()
    assert (
        cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "generate", "--execute", "--resume"])
        == 0
    )
    assert "[RESUME SKIP]" in capsys.readouterr().out

    # 3. `optimize` caches on second run (`[CACHE HIT]`).
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "optimize", "--all"]) == 0
    capsys.readouterr()
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "optimize", "--all"]) == 0
    assert "[CACHE HIT]" in capsys.readouterr().out

    # 4. `promote` writes output + provenance; mutating candidate without --force is blocked.
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "promote", "--approved"]) == 0
    promoted_data = json.loads(manifest_path.read_text(encoding="utf-8"))
    assert "provenance" in promoted_data["assets"][0]
    assert promoted_data["assets"][0]["provenance"]["cacheKey"]

    mutated = tmp_path / "design_sources/candidates/feature_attendance_opt.svg"
    mutated.write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><circle cx="24" cy="24" r="12" fill="#0E9476"/></svg>',
        encoding="utf-8",
    )
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "promote", "--approved"]) == 1

    # 5. `registry --write` & `--check --strict-unused` succeed when referenced, fail when unused.
    assert cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "registry", "--write"]) == 0
    assert (
        cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "registry", "--check", "--strict-unused"])
        == 0
    )
    (tmp_path / "lib/ui/home.dart").write_text("// unused\n", encoding="utf-8")
    assert (
        cli_main(["--mobile-root", str(tmp_path), "--manifest", str(manifest_path), "registry", "--check", "--strict-unused"])
        == 1
    )


def test_a09_registry_detects_duplicate_sha256(tmp_path: Path):
    from registry import audit_asset_usage_and_duplicates

    manifest = {
        "schemaVersion": 1,
        "styleVersion": "hoa-nang-flat-v1",
        "assets": [
            {
                "id": "icon_a",
                "output": "assets/icons/features/a.svg",
                "status": "approved",
                "licenseStatus": "approved",
                "sha256": "samehash123456",
            },
            {
                "id": "icon_b",
                "output": "assets/icons/features/b.svg",
                "status": "approved",
                "licenseStatus": "approved",
                "sha256": "samehash123456",
            },
        ],
    }
    errors, _ = audit_asset_usage_and_duplicates(manifest, tmp_path)
    assert any("Duplicate identical asset content" in e for e in errors)


def test_t_r01_01_requirements_lock_has_no_local_paths():
    """HN-R01 regression: requirements.lock must be portable across Linux/macOS/Windows CI."""
    lock = (PIPELINE_DIR / "requirements.lock").read_text(encoding="utf-8")
    forbidden_tokens = ("file://", "-e ", "/Users/", "/home/", "C:\\", "D:\\")
    for line in lock.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        for bad in forbidden_tokens:
            assert bad not in stripped, f"Non-portable path token {bad!r} found in requirements.lock: {stripped}"
        assert "==" in stripped, f"Every dependency in requirements.lock must be pinned with ==: {stripped}"
