"""Build-time multi-density raster variant generator for Flutter (1.0x, 1.5x, 2.0x, 3.0x, 4.0x).

Strictly rejects artificial upscaling beyond the master image's native pixels,
preserves alpha & aspect ratio via Lanczos resampling, and reports exact RGBA decode memory.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from PIL import Image

from preprocess import inspect_raster


@dataclass(frozen=True)
class DensityVariantReport:
    density: float
    path: Path
    width: int
    height: int
    byte_size: int
    rgba_decode_bytes: int


def density_variant_path(base_output: Path, density: float) -> Path:
    """Return Flutter's canonical asset resolution path for a density multiplier."""
    if abs(density - 1.0) < 1e-6:
        return base_output
    folder = f"{density:.2f}".rstrip("0").rstrip(".")
    if "." not in folder:
        folder = f"{folder}.0"
    return base_output.parent / f"{folder}x" / base_output.name


def generate_density_variants(
    master_path: Path,
    base_output: Path,
    *,
    logical_size: tuple[int, int],
    densities: list[float],
    fmt: str = "webp",
    max_bytes_per_variant: int = 180_000,
    webp_quality: int = 90,
) -> list[DensityVariantReport]:
    """Generate downscaled density variants from an immutable master without upscaling."""
    info = inspect_raster(master_path)
    lw, lh = logical_size
    if lw <= 0 or lh <= 0:
        raise ValueError(f"logical_size must be positive: {logical_size}")

    max_density = max(densities)
    req_w = int(round(lw * max_density))
    req_h = int(round(lh * max_density))
    if info.width < req_w or info.height < req_h:
        raise ValueError(
            f"Master {master_path.name} ({info.width}x{info.height}) is smaller than "
            f"max requested density {max_density}x ({req_w}x{req_h}); upscaling is forbidden."
        )

    reports: list[DensityVariantReport] = []
    with Image.open(master_path) as raw:
        has_alpha = "A" in raw.getbands()
        base_img = raw.convert("RGBA" if has_alpha else "RGB")

        for density in sorted(densities):
            tw = max(1, int(round(lw * density)))
            th = max(1, int(round(lh * density)))
            out_path = density_variant_path(base_output, density)
            out_path.parent.mkdir(parents=True, exist_ok=True)
            resized = base_img.resize((tw, th), Image.Resampling.LANCZOS)

            tmp_path = out_path.with_suffix(f".tmp.{fmt}")
            if fmt == "webp":
                resized.save(tmp_path, format="WEBP", quality=webp_quality, method=6)
            elif fmt == "png":
                resized.save(tmp_path, format="PNG", optimize=True)
            else:
                raise ValueError(f"Unsupported raster format: {fmt}")

            size_bytes = tmp_path.stat().st_size
            if size_bytes > max_bytes_per_variant:
                tmp_path.unlink()
                raise ValueError(
                    f"Variant {out_path} ({size_bytes} bytes) exceeds maxBytesPerVariant ({max_bytes_per_variant})"
                )

            tmp_path.replace(out_path)
            reports.append(
                DensityVariantReport(
                    density=density,
                    path=out_path,
                    width=tw,
                    height=th,
                    byte_size=size_bytes,
                    rgba_decode_bytes=tw * th * 4,
                )
            )

    return reports
