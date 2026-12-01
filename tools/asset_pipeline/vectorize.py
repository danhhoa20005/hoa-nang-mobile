"""Local raster -> pure SVG vectorization powered by VisionCortex VTracer."""

from __future__ import annotations

import xml.etree.ElementTree as ET
from dataclasses import dataclass
from pathlib import Path

import vtracer

from preprocess import preprocess_for_vectorize

SVG_NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG_NS)


@dataclass(frozen=True)
class VectorizeOptions:
    target_viewbox: tuple[int, int, int, int] = (0, 0, 128, 128)
    work_size: tuple[int, int] = (512, 512)
    strip_white_bg: bool = True
    quantize_colors: int | None = 10
    filter_speckle: int = 12
    color_precision: int = 5
    layer_difference: int = 24
    corner_threshold: int = 60
    length_threshold: float = 5.0
    max_iterations: int = 10
    splice_threshold: int = 45
    path_precision: int = 2


def _normalize_svg_viewbox(svg_path: Path, target_vb: tuple[int, int, int, int], work_size: tuple[int, int]) -> None:
    """Normalize VTracer output to clean viewBox matching target aspect ratio without stray canvas bg."""
    raw = svg_path.read_text(encoding="utf-8")
    root = ET.fromstring(raw)
    _, _, vw, vh = target_vb
    ww, wh = work_size
    root.attrib.pop("version", None)
    root.attrib["viewBox"] = f"0 0 {vw} {vh}"
    root.attrib.pop("width", None)
    root.attrib.pop("height", None)

    sx = vw / float(ww)
    sy = vh / float(wh)

    children = list(root)
    wrapper = ET.Element(f"{{{SVG_NS}}}g")
    if abs(sx - 1.0) > 1e-4 or abs(sy - 1.0) > 1e-4:
        wrapper.set("transform", f"scale({sx:.4f} {sy:.4f})")

    for child in children:
        root.remove(child)
        wrapper.append(child)

    if len(wrapper) > 0:
        if "transform" in wrapper.attrib:
            root.append(wrapper)
        else:
            for c in list(wrapper):
                root.append(c)

    svg_path.write_text(ET.tostring(root, encoding="unicode"), encoding="utf-8")


def vectorize_raster_to_svg(src_raster: Path, dst_svg: Path, *, options: VectorizeOptions | None = None) -> Path:
    """Preprocess raster master and trace into clean multi-color spline SVG using VTracer."""
    opts = options or VectorizeOptions()
    dst_svg.parent.mkdir(parents=True, exist_ok=True)
    work_png = dst_svg.with_suffix(".work.png")

    preprocess_for_vectorize(
        src_raster,
        work_png,
        target_size=opts.work_size,
        strip_white_bg=opts.strip_white_bg,
        quantize_colors=opts.quantize_colors,
    )

    try:
        vtracer.convert_image_to_svg_py(
            str(work_png),
            str(dst_svg),
            colormode="color",
            hierarchical="stacked",
            mode="spline",
            filter_speckle=opts.filter_speckle,
            color_precision=opts.color_precision,
            layer_difference=opts.layer_difference,
            corner_threshold=opts.corner_threshold,
            length_threshold=opts.length_threshold,
            max_iterations=opts.max_iterations,
            splice_threshold=opts.splice_threshold,
            path_precision=opts.path_precision,
        )
        _normalize_svg_viewbox(dst_svg, opts.target_viewbox, opts.work_size)
    finally:
        if work_png.exists():
            work_png.unlink()

    return dst_svg
