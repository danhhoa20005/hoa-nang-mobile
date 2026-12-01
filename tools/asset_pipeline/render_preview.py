"""Render real SVG & raster contact sheet previews (Light + Dark, small + large) for visual QA."""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw, ImageFont

from validate_svg import validate_svg_file

PIPELINE_DIR = Path(__file__).resolve().parent
RENDER_SCRIPT = PIPELINE_DIR / "render_svg.mjs"


def render_svg_to_png(svg_path: Path, out_png: Path, *, width: int = 192) -> Path:
    """Render an SVG file to transparent RGBA PNG via pinned @resvg/resvg-js."""
    proc = subprocess.run(
        ["node", str(RENDER_SCRIPT), str(svg_path), str(out_png), str(width)],
        cwd=str(PIPELINE_DIR),
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0 or not out_png.exists():
        raise RuntimeError(f"Resvg render failed for {svg_path}: {proc.stderr or proc.stdout}")
    return out_png


def _load_asset_preview(asset_path: Path, fmt: str, tmp_dir: Path, size: int) -> Image.Image:
    if fmt == "svg":
        png_path = tmp_dir / f"{asset_path.stem}_{size}.png"
        render_svg_to_png(asset_path, png_path, width=size)
        with Image.open(png_path) as im:
            return im.convert("RGBA")
    with Image.open(asset_path) as im:
        rgba = im.convert("RGBA")
        rgba.thumbnail((size, size), Image.Resampling.LANCZOS)
        return rgba


def build_contact_sheet(
    manifest_data: dict[str, Any],
    mobile_root: Path,
    output_png: Path,
    *,
    only_ids: set[str] | None = None,
) -> Path:
    """Compose a light/dark visual QA contact sheet showing every existing asset at small & large scale."""
    entries = []
    for item in manifest_data["assets"]:
        if only_ids and item["id"] not in only_ids:
            continue
        out_path = mobile_root / item["output"]
        if out_path.exists():
            entries.append((item, out_path))

    if not entries:
        raise ValueError("No existing asset files found to render contact sheet")

    cols = 3
    cell_w = 340
    cell_h = 190
    pad = 20
    header_h = 56
    rows = (len(entries) + cols - 1) // cols

    sheet_w = pad + cols * (cell_w + pad)
    sheet_h = header_h + pad + rows * (cell_h + pad)
    sheet = Image.new("RGB", (sheet_w, sheet_h), (243, 248, 252))
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.load_default()

    draw.rectangle([0, 0, sheet_w, header_h], fill=(21, 40, 75))
    draw.text(
        (pad, 18),
        f"HOA NANG SCHOOL - ASSET QA CONTACT SHEET ({len(entries)} assets | Light + Dark | 48px + 96px)",
        fill=(255, 255, 255),
        font=font,
    )

    with tempfile.TemporaryDirectory(prefix="hoanang_qa_") as td:
        tmp = Path(td)
        for idx, (item, out_path) in enumerate(entries):
            r = idx // cols
            c = idx % cols
            x0 = pad + c * (cell_w + pad)
            y0 = header_h + pad + r * (cell_h + pad)

            # Card shell
            draw.rounded_rectangle([x0, y0, x0 + cell_w, y0 + cell_h], radius=14, fill=(255, 255, 255), outline=(220, 232, 244))

            # Light preview box (left) and Dark preview box (right)
            box_w = (cell_w - 24) // 2
            box_h = 112
            lx, ly = x0 + 8, y0 + 8
            dx, dy = lx + box_w + 8, ly
            draw.rounded_rectangle([lx, ly, lx + box_w, ly + box_h], radius=10, fill=(243, 248, 252), outline=(225, 236, 246))
            draw.rounded_rectangle([dx, dy, dx + box_w, dy + box_h], radius=10, fill=(15, 22, 34), outline=(43, 57, 77))

            large = _load_asset_preview(out_path, item["format"], tmp, 92)
            small = _load_asset_preview(out_path, item["format"], tmp, 36)

            # Paste large preview centered-left + small preview bottom-right on BOTH light & dark
            sheet.paste(large, (lx + 10, ly + (box_h - large.height) // 2), large)
            sheet.paste(small, (lx + box_w - small.width - 8, ly + box_h - small.height - 8), small)

            sheet.paste(large, (dx + 10, dy + (box_h - large.height) // 2), large)
            sheet.paste(small, (dx + box_w - small.width - 8, dy + box_h - small.height - 8), small)

            # Metadata footer
            size_kb = out_path.stat().st_size / 1024.0
            meta_extra = ""
            if item["format"] == "svg":
                vr = validate_svg_file(
                    out_path,
                    expected_viewbox=item["viewBox"],
                    max_bytes=item["maxBytes"],
                    max_drawables=item["maxDrawables"],
                )
                if vr.metrics:
                    meta_extra = f" | {vr.metrics.drawable_count} shapes | {vr.metrics.path_command_count} cmds"
            else:
                meta_extra = f" | {item['format'].upper()} {item['densities']}"

            draw.text((x0 + 10, y0 + 128), f"{item['id']} [{item['status']}]", fill=(21, 40, 75), font=font)
            draw.text((x0 + 10, y0 + 146), f"{size_kb:.1f} KiB{meta_extra}", fill=(90, 107, 130), font=font)
            draw.text((x0 + 10, y0 + 164), f"src: {item.get('provider', 'local')} | lic: {item['licenseStatus']}", fill=(14, 148, 118), font=font)

    output_png.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(output_png, format="PNG", optimize=True)
    return output_png
