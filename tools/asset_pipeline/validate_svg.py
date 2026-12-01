"""Security-first SVG XML validator, geometry checker, and budget enforcer.

Treats every SVG from external providers or vectorizers as untrusted input:
- Enforces pre-parse byte cap.
- Uses defusedxml to block DTD, ENTITY expansion, XInclude, and network fetches.
- Enforces strict element & attribute allowlists (rejects <script>, <image>,
  <foreignObject>, <a>, <text>, SMIL animations, on* handlers, external URLs,
  data: URIs, CSS @import, NaN/Infinity coordinates, excessive depth/complexity).
- Never silently strips forbidden elements; rejects the candidate explicitly.
"""

from __future__ import annotations

import math
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable

from defusedxml import ElementTree as DefusedET
from defusedxml.common import DefusedXmlException

SVG_NS = "http://www.w3.org/2000/svg"
ALLOWED_NAMESPACES = {"", SVG_NS}

ALLOWED_ELEMENTS = {
    "svg",
    "g",
    "path",
    "rect",
    "circle",
    "ellipse",
    "line",
    "polyline",
    "polygon",
    "defs",
    "linearGradient",
    "radialGradient",
    "stop",
    "clipPath",
}

DRAWABLE_ELEMENTS = {"path", "rect", "circle", "ellipse", "line", "polyline", "polygon"}

ALLOWED_ATTRIBUTES = {
    "id",
    "viewBox",
    "width",
    "height",
    "xmlns",
    "fill",
    "fill-opacity",
    "fill-rule",
    "stroke",
    "stroke-width",
    "stroke-linecap",
    "stroke-linejoin",
    "stroke-miterlimit",
    "stroke-dasharray",
    "stroke-dashoffset",
    "stroke-opacity",
    "opacity",
    "transform",
    "clip-path",
    "clip-rule",
    "d",
    "x",
    "y",
    "x1",
    "y1",
    "x2",
    "y2",
    "cx",
    "cy",
    "r",
    "rx",
    "ry",
    "points",
    "offset",
    "stop-color",
    "stop-opacity",
    "gradientUnits",
    "gradientTransform",
    "spreadMethod",
    "fx",
    "fy",
    "fr",
    "preserveAspectRatio",
}

FORBIDDEN_VALUE_PATTERNS = (
    re.compile(r"javascript\s*:", re.IGNORECASE),
    re.compile(r"data\s*:", re.IGNORECASE),
    re.compile(r"file\s*:", re.IGNORECASE),
    re.compile(r"https?\s*:", re.IGNORECASE),
    re.compile(r"//"),
    re.compile(r"@import", re.IGNORECASE),
    re.compile(r"expression\s*\(", re.IGNORECASE),
)

URL_REF_RE = re.compile(r"url\(\s*(['\"]?)(.*?)\1\s*\)", re.IGNORECASE)
PATH_CMD_RE = re.compile(r"[MmZzLlHhVvCcSsQqTtAa]")
NUMBER_TOKEN_RE = re.compile(r"\b(?:NaN|Infinity|-Infinity)\b", re.IGNORECASE)
XML_PI_RE = re.compile(rb"<\?(?!xml[\s?])", re.IGNORECASE)
LENGTH_RE = re.compile(r"^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(px|pt|em|rem|%)?\s*$")

HARD_PREPARSE_MAX_BYTES = 512 * 1024  # 512 KiB pre-parse DOS guard
MAX_TREE_DEPTH = 24
DEFAULT_MAX_PATH_COMMANDS = 12000


def _parse_positive_dimension(raw: str) -> float | None:
    m = LENGTH_RE.match(raw)
    if not m:
        return None
    val = float(m.group(1))
    if not math.isfinite(val) or val <= 0:
        return None
    return val


@dataclass(frozen=True)
class SvgMetrics:
    byte_size: int
    view_box: tuple[float, float, float, float]
    node_count: int
    drawable_count: int
    path_command_count: int
    max_depth: int


@dataclass
class SvgValidationResult:
    ok: bool
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    metrics: SvgMetrics | None = None


def _split_tag(tag: str) -> tuple[str, str]:
    if tag.startswith("{"):
        ns, local = tag[1:].split("}", 1)
        return ns, local
    return "", tag


def _parse_viewbox(raw: str | None) -> tuple[float, float, float, float] | None:
    if not raw:
        return None
    parts = re.split(r"[\s,]+", raw.strip())
    if len(parts) != 4:
        return None
    try:
        vals = tuple(float(p) for p in parts)
    except ValueError:
        return None
    if not all(math.isfinite(v) for v in vals):
        return None
    if vals[2] <= 0 or vals[3] <= 0:
        return None
    return vals  # type: ignore[return-value]


def validate_svg_bytes(
    raw_bytes: bytes,
    *,
    expected_viewbox: Iterable[float] | None = None,
    max_bytes: int = 100 * 1024,
    max_drawables: int = 350,
    max_path_commands: int = DEFAULT_MAX_PATH_COMMANDS,
    max_nodes: int = 1500,
) -> SvgValidationResult:
    """Validate raw SVG bytes for security, XML safety, geometry, and budgets."""
    errors: list[str] = []
    warnings: list[str] = []

    if not raw_bytes:
        return SvgValidationResult(ok=False, errors=["Empty SVG payload"])
    if len(raw_bytes) > HARD_PREPARSE_MAX_BYTES:
        return SvgValidationResult(
            ok=False,
            errors=[f"SVG exceeds hard pre-parse size limit ({len(raw_bytes)} > {HARD_PREPARSE_MAX_BYTES} bytes)"],
        )

    # Reject binary raster masquerading as SVG before XML parsing.
    if raw_bytes[:4] in (b"\x89PNG", b"\xff\xd8\xff\xe0", b"\xff\xd8\xff\xe1", b"RIFF"):
        return SvgValidationResult(ok=False, errors=["Binary raster image masquerading as .svg"])

    # Reject non-declaration XML processing instructions (e.g. <?xml-stylesheet ...?>).
    if XML_PI_RE.search(raw_bytes):
        return SvgValidationResult(ok=False, errors=["Forbidden XML processing instruction (e.g. xml-stylesheet)"])

    try:
        root = DefusedET.fromstring(raw_bytes)
    except DefusedXmlException as exc:
        return SvgValidationResult(ok=False, errors=[f"Blocked unsafe XML construct (DTD/Entity): {exc}"])
    except Exception as exc:
        return SvgValidationResult(ok=False, errors=[f"Invalid XML: {exc}"])

    root_ns, root_local = _split_tag(root.tag)
    if root_local != "svg" or root_ns not in ALLOWED_NAMESPACES:
        return SvgValidationResult(ok=False, errors=[f"Root must be <svg> in SVG namespace, got {root.tag!r}"])

    for dim_attr in ("width", "height"):
        if dim_attr in root.attrib and _parse_positive_dimension(root.attrib[dim_attr]) is None:
            errors.append(f"Invalid non-positive or non-finite {dim_attr} on <svg>: {root.attrib[dim_attr]!r}")

    vb = _parse_viewbox(root.attrib.get("viewBox"))
    if vb is None:
        errors.append("Missing or invalid finite positive viewBox on <svg>")
    elif expected_viewbox is not None:
        exp = tuple(float(v) for v in expected_viewbox)
        exp_ratio = exp[2] / exp[3]
        got_ratio = vb[2] / vb[3]
        if abs(exp_ratio - got_ratio) > 0.03:
            errors.append(f"viewBox aspect ratio mismatch: got {vb} (ratio {got_ratio:.3f}), expected {exp}")

    # Collect all defined IDs first so internal url(#id) references can be verified.
    defined_ids: set[str] = set()
    node_count = 0
    drawable_count = 0
    path_command_count = 0
    max_depth = 0
    referenced_ids: list[tuple[str, str]] = []

    stack: list[tuple[object, int]] = [(root, 1)]
    while stack:
        elem, depth = stack.pop()
        node_count += 1
        max_depth = max(max_depth, depth)
        if depth > MAX_TREE_DEPTH:
            errors.append(f"XML tree depth {depth} exceeds limit {MAX_TREE_DEPTH}")
            break
        if node_count > max_nodes:
            errors.append(f"SVG node count exceeds limit {max_nodes}")
            break

        ns, local = _split_tag(elem.tag)  # type: ignore[attr-defined]
        if ns not in ALLOWED_NAMESPACES:
            errors.append(f"Disallowed XML namespace {ns!r} on <{local}>")
        if local not in ALLOWED_ELEMENTS:
            errors.append(f"Forbidden SVG element <{local}>")
        if local in DRAWABLE_ELEMENTS:
            drawable_count += 1

        attrib: dict[str, str] = elem.attrib  # type: ignore[attr-defined]
        if "id" in attrib:
            defined_ids.add(attrib["id"])

        for raw_attr, val in attrib.items():
            attr_ns, attr_local = _split_tag(raw_attr)
            if attr_ns:
                errors.append(f"Forbidden namespaced attribute {raw_attr!r} on <{local}>")
                continue
            if attr_local.lower().startswith("on"):
                errors.append(f"Forbidden event handler attribute {attr_local!r} on <{local}>")
                continue
            if attr_local not in ALLOWED_ATTRIBUTES:
                errors.append(f"Disallowed attribute {attr_local!r} on <{local}>")
                continue
            if NUMBER_TOKEN_RE.search(val):
                errors.append(f"Non-finite numeric value in {attr_local!r} on <{local}>")
            for pat in FORBIDDEN_VALUE_PATTERNS:
                if pat.search(val):
                    errors.append(f"Forbidden URL/script/data value in {attr_local!r} on <{local}>")
                    break
            for m in URL_REF_RE.finditer(val):
                target = m.group(2).strip()
                if not target.startswith("#") or len(target) <= 1:
                    errors.append(f"Only internal url(#id) allowed in {attr_local!r}, got {target!r}")
                else:
                    referenced_ids.append((local, target[1:]))

            if local == "path" and attr_local == "d":
                path_command_count += len(PATH_CMD_RE.findall(val))

        for child in list(elem):  # type: ignore[call-overload]
            stack.append((child, depth + 1))

    for local, ref_id in referenced_ids:
        if ref_id not in defined_ids:
            errors.append(f"Broken internal reference url(#{ref_id}) on <{local}>")

    if drawable_count == 0:
        errors.append("Blank SVG: zero drawable vector elements found")

    if len(raw_bytes) > max_bytes:
        errors.append(f"SVG byte size {len(raw_bytes)} exceeds budget {max_bytes}")
    if drawable_count > max_drawables:
        errors.append(f"SVG drawable count {drawable_count} exceeds budget {max_drawables}")
    if path_command_count > max_path_commands:
        errors.append(f"SVG path commands {path_command_count} exceed budget {max_path_commands}")

    metrics = (
        SvgMetrics(
            byte_size=len(raw_bytes),
            view_box=vb or (0.0, 0.0, 0.0, 0.0),
            node_count=node_count,
            drawable_count=drawable_count,
            path_command_count=path_command_count,
            max_depth=max_depth,
        )
        if vb is not None
        else None
    )
    return SvgValidationResult(ok=not errors, errors=errors, warnings=warnings, metrics=metrics)


def validate_svg_file(
    svg_path: Path,
    *,
    expected_viewbox: Iterable[float] | None = None,
    max_bytes: int = 100 * 1024,
    max_drawables: int = 350,
    max_path_commands: int = DEFAULT_MAX_PATH_COMMANDS,
) -> SvgValidationResult:
    """Validate an SVG file on disk."""
    if not svg_path.exists():
        return SvgValidationResult(ok=False, errors=[f"File not found: {svg_path}"])
    return validate_svg_bytes(
        svg_path.read_bytes(),
        expected_viewbox=expected_viewbox,
        max_bytes=max_bytes,
        max_drawables=max_drawables,
        max_path_commands=max_path_commands,
    )
