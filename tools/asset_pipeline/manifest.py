"""Manifest loader, strict schema validator, and SHA-256 provenance utilities."""

from __future__ import annotations

import hashlib
import json
import re
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

SNAKE_CASE_RE = re.compile(r"^[a-z][a-z0-9_]*$")
VALID_FORMATS = {"svg", "webp", "png"}
VALID_STATUSES = {
    "planned",
    "generated",
    "vectorized",
    "validated",
    "approved",
    "rejected",
    "blocked_provider",
}
VALID_LICENSE_STATUSES = {"pending", "approved", "rejected"}
VALID_COLOR_MODES = {"multicolor", "monochrome", "raster"}
ALLOWED_OUTPUT_ROOTS = ("assets/",)
ALLOWED_SOURCE_ROOTS = ("design_sources/",)
FORBIDDEN_PROVENANCE_KEYS = {"apikey", "api_key", "token", "secret", "authorization", "password"}


class ManifestValidationError(ValueError):
    """Raised when asset_manifest.json violates schema or security invariants."""


def mobile_root_from(path: Path | None = None) -> Path:
    """Resolve mobile/ root directory reliably regardless of current working directory."""
    if path is not None:
        return path.resolve()
    return Path(__file__).resolve().parents[2]


def sha256_file(path: Path) -> str:
    """Compute SHA-256 hex digest of a file."""
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def sha256_text(text: str) -> str:
    """Compute SHA-256 hex digest of UTF-8 text."""
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def _validate_safe_relpath(raw: Any, field: str, allowed_prefixes: tuple[str, ...]) -> str:
    if not isinstance(raw, str) or not raw.strip():
        raise ManifestValidationError(f"{field} must be a non-empty relative path")
    p = Path(raw)
    if p.is_absolute() or ".." in p.parts or raw.startswith("/"):
        raise ManifestValidationError(f"{field} contains forbidden path traversal: {raw}")
    norm = p.as_posix()
    if not any(norm.startswith(prefix) for prefix in allowed_prefixes):
        raise ManifestValidationError(f"{field} must reside under {allowed_prefixes}: {raw}")
    return norm


def validate_manifest_data(data: dict[str, Any]) -> list[str]:
    """Validate manifest dict in-memory. Raises ManifestValidationError on fatal schema errors."""
    if not isinstance(data, dict):
        raise ManifestValidationError("Manifest root must be a JSON object")
    if data.get("schemaVersion") != 1:
        raise ManifestValidationError("schemaVersion must equal 1")
    style = data.get("styleVersion")
    if not isinstance(style, str) or not style.strip():
        raise ManifestValidationError("styleVersion must be a non-empty string")
    assets = data.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ManifestValidationError("assets must be a non-empty list")

    seen_ids: set[str] = set()
    seen_outputs: set[str] = set()
    warnings: list[str] = []

    for idx, entry in enumerate(assets):
        if not isinstance(entry, dict):
            raise ManifestValidationError(f"assets[{idx}] must be an object")
        aid = entry.get("id")
        if not isinstance(aid, str) or not SNAKE_CASE_RE.match(aid):
            raise ManifestValidationError(f"assets[{idx}].id must be snake_case: {aid!r}")
        if aid in seen_ids:
            raise ManifestValidationError(f"Duplicate asset id: {aid}")
        seen_ids.add(aid)

        out = _validate_safe_relpath(entry.get("output"), f"{aid}.output", ALLOWED_OUTPUT_ROOTS)
        if out in seen_outputs:
            raise ManifestValidationError(f"Duplicate output path: {out}")
        seen_outputs.add(out)

        if entry.get("source") is not None:
            _validate_safe_relpath(entry.get("source"), f"{aid}.source", ALLOWED_SOURCE_ROOTS)
        if entry.get("promptFile") is not None:
            _validate_safe_relpath(entry.get("promptFile"), f"{aid}.promptFile", ALLOWED_SOURCE_ROOTS)

        fmt = entry.get("format")
        if fmt not in VALID_FORMATS:
            raise ManifestValidationError(f"{aid}.format invalid: {fmt!r}")
        if not out.endswith(f".{fmt}"):
            raise ManifestValidationError(f"{aid}.output ({out}) must end with .{fmt}")

        logical = entry.get("logicalSize")
        if (
            not isinstance(logical, list)
            or len(logical) != 2
            or not all(isinstance(v, (int, float)) and v > 0 for v in logical)
        ):
            raise ManifestValidationError(f"{aid}.logicalSize must be [w>0, h>0]")

        if fmt == "svg":
            vb = entry.get("viewBox")
            if (
                not isinstance(vb, list)
                or len(vb) != 4
                or not all(isinstance(v, (int, float)) for v in vb)
                or vb[2] <= 0
                or vb[3] <= 0
            ):
                raise ManifestValidationError(f"{aid}.viewBox must be [x, y, w>0, h>0]")
            for budget_key in ("maxBytes", "maxDrawables"):
                val = entry.get(budget_key)
                if not isinstance(val, int) or val <= 0:
                    raise ManifestValidationError(f"{aid}.{budget_key} must be a positive integer")
            color_mode = entry.get("colorMode")
            if color_mode not in {"multicolor", "monochrome"}:
                raise ManifestValidationError(f"{aid}.colorMode must be multicolor|monochrome for SVG")
        else:
            densities = entry.get("densities")
            if (
                not isinstance(densities, list)
                or not densities
                or not all(isinstance(d, (int, float)) and 0.5 <= d <= 4.0 for d in densities)
            ):
                raise ManifestValidationError(f"{aid}.densities must be a non-empty list in [0.5..4.0]")
            mb = entry.get("maxBytesPerVariant")
            if not isinstance(mb, int) or mb <= 0:
                raise ManifestValidationError(f"{aid}.maxBytesPerVariant must be a positive integer")

        status = entry.get("status")
        if status not in VALID_STATUSES:
            raise ManifestValidationError(f"{aid}.status invalid: {status!r}")
        lic = entry.get("licenseStatus")
        if lic not in VALID_LICENSE_STATUSES:
            raise ManifestValidationError(f"{aid}.licenseStatus invalid: {lic!r}")
        if status == "approved" and lic != "approved":
            raise ManifestValidationError(f"{aid}: approved asset MUST have licenseStatus='approved'")
        if status == "approved" and not entry.get("sha256"):
            warnings.append(f"{aid}: approved asset missing sha256 (run promote/registry)")

        prov = entry.get("provenance")
        if prov is not None:
            if not isinstance(prov, dict):
                raise ManifestValidationError(f"{aid}.provenance must be an object")
            for k in prov:
                if str(k).lower() in FORBIDDEN_PROVENANCE_KEYS:
                    raise ManifestValidationError(f"{aid}.provenance contains forbidden secret key: {k!r}")

    return warnings


def get_pinned_tool_versions(pipeline_dir: Path | None = None) -> dict[str, str]:
    """Read pinned Python & Node tool versions from lockfiles for deterministic cache keys & provenance."""
    pdir = pipeline_dir or Path(__file__).resolve().parent
    versions: dict[str, str] = {}
    req_lock = pdir / "requirements.lock"
    if req_lock.exists():
        for line in req_lock.read_text(encoding="utf-8").splitlines():
            clean = line.strip()
            if "==" in clean and not clean.startswith("#"):
                pkg, ver = clean.split("==", 1)
                versions[pkg.strip().lower()] = ver.strip()
    pkg_lock = pdir / "package-lock.json"
    if pkg_lock.exists():
        try:
            lock_data = json.loads(pkg_lock.read_text(encoding="utf-8"))
            pkgs = lock_data.get("packages", {})
            for node_pkg in ("svgo", "@resvg/resvg-js"):
                entry = pkgs.get(f"node_modules/{node_pkg}")
                if isinstance(entry, dict) and entry.get("version"):
                    versions[node_pkg] = str(entry["version"])
        except Exception:  # noqa: BLE001
            pass
    return dict(sorted(versions.items()))


def compute_asset_cache_key(
    item: dict[str, Any],
    style_version: str,
    mobile_root: Path,
    tool_versions: dict[str, str] | None = None,
) -> tuple[str, dict[str, Any]]:
    """Compute a deterministic input/prompt/style/tool-version cache key and hash components."""
    versions = tool_versions if tool_versions is not None else get_pinned_tool_versions()
    prompt_hash: str | None = None
    if item.get("promptFile"):
        pf = mobile_root / item["promptFile"]
        if pf.exists():
            prompt_hash = sha256_file(pf)

    source_hash: str | None = None
    if item.get("source"):
        sf = mobile_root / item["source"]
        if sf.exists():
            source_hash = sha256_file(sf)

    ref_hashes: dict[str, str] = {}
    for ref in item.get("referenceFiles") or []:
        rf = mobile_root / ref
        if rf.exists():
            ref_hashes[ref] = sha256_file(rf)

    payload = {
        "id": item["id"],
        "styleVersion": style_version,
        "format": item["format"],
        "logicalSize": item["logicalSize"],
        "viewBox": item.get("viewBox"),
        "densities": item.get("densities"),
        "provider": item.get("provider"),
        "model": item.get("model"),
        "promptHash": prompt_hash,
        "sourceHash": source_hash,
        "referenceHashes": ref_hashes,
        "vectorizeOptions": item.get("vectorizeOptions"),
        "toolVersions": versions,
    }
    cache_key = sha256_text(json.dumps(payload, sort_keys=True, separators=(",", ":")))
    components = {
        "promptHash": prompt_hash,
        "sourceHash": source_hash,
        "referenceHashes": ref_hashes,
        "toolVersions": versions,
    }
    return cache_key, components


def build_provenance_record(
    item: dict[str, Any],
    style_version: str,
    mobile_root: Path,
    *,
    conversion_steps: list[str],
    request_id: str | None = None,
) -> dict[str, Any]:
    """Build an auditable, secret-free provenance block for an approved asset."""
    cache_key, comp = compute_asset_cache_key(item, style_version, mobile_root)
    return {
        "jobId": f"{item['id']}-{cache_key[:10]}",
        "cacheKey": cache_key,
        "promptHash": comp["promptHash"],
        "sourceHash": comp["sourceHash"],
        "referenceHashes": comp["referenceHashes"],
        "requestId": (request_id or "local-deterministic")[:24],
        "conversionSteps": conversion_steps,
        "toolVersions": comp["toolVersions"],
        "promotedAt": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
    }


def load_manifest(manifest_path: Path) -> dict[str, Any]:
    """Read and validate asset_manifest.json."""
    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    validate_manifest_data(data)
    return data


def save_manifest(manifest_path: Path, data: dict[str, Any]) -> None:
    """Validate and atomically write asset_manifest.json."""
    validate_manifest_data(data)
    tmp = manifest_path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    tmp.replace(manifest_path)
