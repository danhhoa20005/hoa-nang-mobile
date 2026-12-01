"""Raster preprocessing before vectorization or density generation.

Handles safe image decoding (pixel bomb guard), exterior white-background
segmentation (preserving interior whites like eyes/clouds), optical padding,
and controlled flat-art palette quantization.
"""

from __future__ import annotations

from collections import deque
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

MAX_SAFE_PIXELS = 16_000_000  # 16 MP guard against malformed decompression bombs


@dataclass(frozen=True)
class RasterInfo:
    format: str
    mode: str
    width: int
    height: int
    has_alpha: bool
    byte_size: int


def inspect_raster(path: Path) -> RasterInfo:
    """Decode header/pixels safely and return verified image metadata."""
    Image.MAX_IMAGE_PIXELS = MAX_SAFE_PIXELS
    with Image.open(path) as img:
        img.verify()
    with Image.open(path) as img:
        w, h = img.size
        if w * h > MAX_SAFE_PIXELS:
            raise ValueError(f"Image exceeds max safe pixel count ({w}x{h})")
        return RasterInfo(
            format=(img.format or "UNKNOWN").upper(),
            mode=img.mode,
            width=w,
            height=h,
            has_alpha="A" in img.getbands(),
            byte_size=path.stat().st_size,
        )


def remove_exterior_white_bg(img: Image.Image, *, threshold: int = 236, feather_floor: int = 216) -> Image.Image:
    """Flood-fill exterior near-white background to alpha=0 while keeping interior whites intact."""
    rgba = img.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()
    visited = [[False] * w for _ in range(h)]
    q: deque[tuple[int, int]] = deque()

    for x in range(w):
        q.append((x, 0))
        q.append((x, h - 1))
    for y in range(h):
        q.append((0, y))
        q.append((w - 1, y))

    while q:
        x, y = q.popleft()
        if x < 0 or x >= w or y < 0 or y >= h or visited[y][x]:
            continue
        r, g, b, a = px[x, y]
        if a == 0 or (r >= threshold and g >= threshold and b >= threshold):
            visited[y][x] = True
            px[x, y] = (255, 255, 255, 0)
            q.append((x + 1, y))
            q.append((x - 1, y))
            q.append((x, y + 1))
            q.append((x, y - 1))

    # Anti-alias 1px halo fringe touching transparent exterior.
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            r, g, b, a = px[x, y]
            if a > 0 and r >= feather_floor and g >= feather_floor and b >= feather_floor:
                if any(px[nx, ny][3] == 0 for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
                    lum = (r + g + b) / 3.0
                    new_a = max(0, min(255, int((248.0 - lum) / max(1.0, 248.0 - feather_floor) * 255.0)))
                    px[x, y] = (r, g, b, new_a)

    return rgba


def preprocess_for_vectorize(
    src_path: Path,
    dst_path: Path,
    *,
    target_size: tuple[int, int] = (512, 512),
    strip_white_bg: bool = True,
    quantize_colors: int | None = 12,
    padding_ratio: float = 0.08,
) -> Path:
    """Prepare a clean RGBA PNG canvas for deterministic VTracer vectorization."""
    inspect_raster(src_path)
    with Image.open(src_path) as raw:
        img = raw.convert("RGBA")

    if strip_white_bg:
        img = remove_exterior_white_bg(img)

    bbox = img.getbbox()
    if bbox is not None:
        img = img.crop(bbox)

    tw, th = target_size
    pad_x = int(tw * padding_ratio)
    pad_y = int(th * padding_ratio)
    avail_w = max(1, tw - pad_x * 2)
    avail_h = max(1, th - pad_y * 2)
    scale = min(avail_w / img.width, avail_h / img.height)
    new_w = max(1, int(round(img.width * scale)))
    new_h = max(1, int(round(img.height * scale)))
    resized = img.resize((new_w, new_h), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    canvas.paste(resized, ((tw - new_w) // 2, (th - new_h) // 2), resized)

    if quantize_colors is not None and quantize_colors >= 2:
        # Quantize ONLY opaque pixels so transparent exterior never steals palette slots
        # and small accent colors (sun, heart, Wi-Fi arc, pencil) keep full saturation.
        alpha = canvas.getchannel("A")
        clean_alpha = alpha.point(lambda a: 255 if a >= 128 else 0)
        opaque_pixels = [px[:3] for px in canvas.getdata() if px[3] >= 128]
        if opaque_pixels:
            sample = Image.new("RGB", (len(opaque_pixels), 1))
            sample.putdata(opaque_pixels)
            palette_img = sample.quantize(
                colors=quantize_colors,
                method=Image.Quantize.MEDIANCUT,
                dither=Image.Dither.NONE,
            )
            rgb_q = canvas.convert("RGB").quantize(palette=palette_img, dither=Image.Dither.NONE)
            canvas = rgb_q.convert("RGBA")
            canvas.putalpha(clean_alpha)
    else:
        # Crisp alpha edge without color quantization for already-flat 4-6 color artwork.
        alpha = canvas.getchannel("A")
        canvas.putalpha(alpha.point(lambda a: 255 if a >= 128 else 0))

    dst_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dst_path, format="PNG", optimize=True)
    return dst_path
