"""SVGO optimizer wrapper (pinned Node tool) and Flutter vector_graphics_compiler check."""

from __future__ import annotations

import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

from validate_svg import validate_svg_file

PIPELINE_DIR = Path(__file__).resolve().parent
SVGO_CONFIG = PIPELINE_DIR / "svgo.config.mjs"


@dataclass(frozen=True)
class OptimizeResult:
    ok: bool
    bytes_before: int
    bytes_after: int
    errors: list[str]


def optimize_svg_file(
    src_svg: Path,
    dst_svg: Path,
    *,
    expected_viewbox: Iterable[float] | None = None,
    max_bytes: int = 100 * 1024,
    max_drawables: int = 350,
) -> OptimizeResult:
    """Validate before SVGO, run pinned SVGO, re-validate viewBox/security/budgets after."""
    pre = validate_svg_file(
        src_svg,
        expected_viewbox=expected_viewbox,
        max_bytes=max(max_bytes * 4, 256 * 1024),
        max_drawables=max(max_drawables * 2, 600),
    )
    if not pre.ok or pre.metrics is None:
        return OptimizeResult(
            ok=False,
            bytes_before=src_svg.stat().st_size if src_svg.exists() else 0,
            bytes_after=0,
            errors=[f"Pre-SVGO validation failed: {e}" for e in pre.errors],
        )

    bytes_before = pre.metrics.byte_size
    dst_svg.parent.mkdir(parents=True, exist_ok=True)
    tmp_out = dst_svg.with_suffix(".svgo.tmp.svg")

    proc = subprocess.run(
        ["npx", "--no-install", "svgo", "--config", str(SVGO_CONFIG), "-i", str(src_svg), "-o", str(tmp_out)],
        cwd=str(PIPELINE_DIR),
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0 or not tmp_out.exists():
        if tmp_out.exists():
            tmp_out.unlink()
        return OptimizeResult(
            ok=False,
            bytes_before=bytes_before,
            bytes_after=0,
            errors=[f"SVGO failed (exit {proc.returncode}): {proc.stderr.strip() or proc.stdout.strip()}"],
        )

    post = validate_svg_file(
        tmp_out,
        expected_viewbox=expected_viewbox or pre.metrics.view_box,
        max_bytes=max_bytes,
        max_drawables=max_drawables,
    )
    if not post.ok or post.metrics is None:
        tmp_out.unlink()
        return OptimizeResult(
            ok=False,
            bytes_before=bytes_before,
            bytes_after=0,
            errors=[f"Post-SVGO validation failed: {e}" for e in post.errors],
        )

    # Guarantee SVGO preserved viewBox identically.
    if post.metrics.view_box != pre.metrics.view_box:
        tmp_out.unlink()
        return OptimizeResult(
            ok=False,
            bytes_before=bytes_before,
            bytes_after=0,
            errors=[f"SVGO mutated viewBox: {pre.metrics.view_box} -> {post.metrics.view_box}"],
        )

    tmp_out.replace(dst_svg)
    return OptimizeResult(ok=True, bytes_before=bytes_before, bytes_after=post.metrics.byte_size, errors=[])


def verify_flutter_vector_compile(svg_path: Path, mobile_root: Path) -> tuple[bool, str]:
    """Run dart run vector_graphics_compiler into a portable temp directory to prove Flutter compatibility."""
    with tempfile.TemporaryDirectory(prefix="hoanang_vec_") as tmp_dir:
        out_vec = Path(tmp_dir) / f"{svg_path.stem}.svg.vec"
        proc = subprocess.run(
            [
                "dart",
                "run",
                "vector_graphics_compiler",
                "-i",
                str(svg_path),
                "-o",
                str(out_vec),
                "--no-optimize-masks",
                "--no-optimize-clips",
                "--no-optimize-overdraw",
                "--no-tessellate",
            ],
            cwd=str(mobile_root),
            capture_output=True,
            text=True,
            check=False,
        )
        if proc.returncode != 0 or not out_vec.exists() or out_vec.stat().st_size == 0:
            detail = (proc.stderr or proc.stdout).strip()
            return False, f"vector_graphics_compiler failed (exit {proc.returncode}): {detail}"
        return True, f"compiled {out_vec.stat().st_size} bytes .vec"
