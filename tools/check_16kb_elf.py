#!/usr/bin/env python3
"""Kiểm tra căn chỉnh ELF 16 KB (p_align >= 0x4000) cho thư viện native Android 64-bit (HN-004).

Hỗ trợ kiểm tra trực tiếp trên:
- File `.apk` hoặc `.aab` (đọc các entry `.so` bên trong gói ZIP)
- Thư mục chứa file `.so` (ví dụ `build/app/intermediates/merged_native_libs`)
- File `.so` đơn lẻ

Trả về mã thoát khác 0 nếu bất kỳ thư viện 64-bit (`arm64-v8a`, `x86_64` hoặc ELF64) nào có
segment `PT_LOAD` với `p_align < 16384` (0x4000) hoặc không chia hết cho 16384.
"""

from __future__ import annotations

import argparse
import os
import pathlib
import struct
import sys
import zipfile
from dataclasses import dataclass

ELF_MAGIC = b"\x7fELF"
ELFCLASS32 = 1
ELFCLASS64 = 2
ELFDATA2LSB = 1
ELFDATA2MSB = 2
PT_LOAD = 1
PN_XNUM = 0xFFFF
MIN_ALIGN_BYTES = 16384  # 0x4000 (16 KB)

ARCH_NAMES = {
    3: "x86",
    40: "arm",
    62: "x86_64",
    183: "aarch64",
    243: "riscv",
}

ABIS_64BIT = {"arm64-v8a", "x86_64", "riscv64"}
ABIS_32BIT = {"armeabi-v7a", "armeabi", "x86", "mips"}


@dataclass(frozen=True)
class ElfCheckResult:
    source: str
    abi: str
    library: str
    elf_class: int
    arch: str
    min_pt_load_align: int | None
    pt_load_aligns: tuple[int, ...]
    status: str
    detail: str


def infer_abi(path_str: str) -> str:
    parts = path_str.replace("\\", "/").split("/")
    for part in reversed(parts[:-1]):
        if part in ABIS_64BIT or part in ABIS_32BIT:
            return part
    return "unknown"


def parse_elf(data: bytes, source: str, member_path: str) -> ElfCheckResult:
    abi = infer_abi(member_path)
    lib_name = pathlib.PurePosixPath(member_path.replace("\\", "/")).name

    if len(data) < 52 or data[:4] != ELF_MAGIC:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=0,
            arch="invalid",
            min_pt_load_align=None,
            pt_load_aligns=(),
            status="FAIL",
            detail="Not a valid ELF binary",
        )

    ei_class = data[4]
    ei_data = data[5]
    if ei_data == ELFDATA2LSB:
        endian = "<"
    elif ei_data == ELFDATA2MSB:
        endian = ">"
    else:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=ei_class,
            arch="unknown",
            min_pt_load_align=None,
            pt_load_aligns=(),
            status="FAIL",
            detail=f"Unsupported ELF endianness ({ei_data})",
        )

    e_machine = struct.unpack_from(f"{endian}H", data, 18)[0]
    arch = ARCH_NAMES.get(e_machine, f"machine({e_machine})")

    if ei_class == ELFCLASS32:
        if abi in ABIS_64BIT:
            return ElfCheckResult(
                source=source,
                abi=abi,
                library=lib_name,
                elf_class=32,
                arch=arch,
                min_pt_load_align=None,
                pt_load_aligns=(),
                status="FAIL",
                detail=f"32-bit ELF placed inside 64-bit ABI folder '{abi}'",
            )
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=32,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            status="SKIP",
            detail="32-bit ABI (16 KB gate applies to 64-bit)",
        )

    if ei_class != ELFCLASS64 or len(data) < 64:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=ei_class,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            status="FAIL",
            detail=f"Unsupported or truncated ELF class ({ei_class})",
        )

    # ELF64 header offsets: e_phoff @32 (Q), e_shoff @40 (Q), e_phentsize @54 (H), e_phnum @56 (H), e_shentsize @58 (H)
    e_phoff = struct.unpack_from(f"{endian}Q", data, 32)[0]
    e_shoff = struct.unpack_from(f"{endian}Q", data, 40)[0]
    e_phentsize, e_phnum, e_shentsize = struct.unpack_from(f"{endian}HHH", data, 54)

    if e_phnum == PN_XNUM and e_shoff != 0 and e_shoff + 64 <= len(data):
        # Extended program header count stored in section header 0 sh_info (offset 44 in Elf64_Shdr)
        e_phnum = struct.unpack_from(f"{endian}I", data, e_shoff + 44)[0]

    if e_phentsize < 56 or e_phoff == 0 or e_phnum == 0:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=64,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            status="FAIL",
            detail="Missing ELF64 program header table",
        )

    aligns: list[int] = []
    for i in range(e_phnum):
        ph_offset = e_phoff + i * e_phentsize
        if ph_offset + 56 > len(data):
            return ElfCheckResult(
                source=source,
                abi=abi,
                library=lib_name,
                elf_class=64,
                arch=arch,
                min_pt_load_align=None,
                pt_load_aligns=tuple(aligns),
                status="FAIL",
                detail=f"Truncated program header #{i}",
            )
        p_type, _p_flags, _p_off, _p_vaddr, _p_paddr, _p_filesz, _p_memsz, p_align = struct.unpack_from(
            f"{endian}IIQQQQQQ",
            data,
            ph_offset,
        )
        if p_type == PT_LOAD:
            aligns.append(p_align)

    if not aligns:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=64,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            status="FAIL",
            detail="No PT_LOAD segments found",
        )

    min_align = min(aligns)
    aligned_ok = all(a >= MIN_ALIGN_BYTES and (a % MIN_ALIGN_BYTES == 0) for a in aligns)
    if aligned_ok:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=64,
            arch=arch,
            min_pt_load_align=min_align,
            pt_load_aligns=tuple(aligns),
            status="PASS",
            detail=f"{len(aligns)} PT_LOAD segment(s) >= 16 KB",
        )
    return ElfCheckResult(
        source=source,
        abi=abi,
        library=lib_name,
        elf_class=64,
        arch=arch,
        min_pt_load_align=min_align,
        pt_load_aligns=tuple(aligns),
        status="FAIL",
        detail=f"PT_LOAD p_align min=0x{min_align:x} ({min_align} B) < 0x4000 (16384 B)",
    )


def inspect_target(target: pathlib.Path) -> list[ElfCheckResult]:
    results: list[ElfCheckResult] = []
    if not target.exists():
        raise FileNotFoundError(f"Target path does not exist: {target}")

    if target.is_file() and target.suffix.lower() in {".apk", ".aab", ".zip"}:
        with zipfile.ZipFile(target, "r") as zf:
            so_entries = sorted(name for name in zf.namelist() if name.endswith(".so"))
            for name in so_entries:
                results.append(parse_elf(zf.read(name), source=target.name, member_path=name))
    elif target.is_file() and target.suffix.lower() == ".so":
        results.append(parse_elf(target.read_bytes(), source=target.parent.name, member_path=str(target)))
    elif target.is_dir():
        so_files = sorted(target.rglob("*.so"))
        for so_file in so_files:
            rel = so_file.relative_to(target).as_posix()
            results.append(parse_elf(so_file.read_bytes(), source=target.name, member_path=rel))
    else:
        raise ValueError(f"Unsupported target (expected .apk, .aab, .so, or directory): {target}")

    return results


def discover_default_targets(mobile_root: pathlib.Path) -> list[pathlib.Path]:
    candidates = [
        mobile_root / "build/app/outputs/flutter-apk/app-debug.apk",
        mobile_root / "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk",
        mobile_root / "build/app/outputs/flutter-apk/app-x86_64-release.apk",
        mobile_root / "build/app/outputs/bundle/release/app-release.aab",
    ]
    found = [p for p in candidates if p.is_file()]
    if found:
        return found
    merged = mobile_root / "build/app/intermediates/merged_native_libs"
    if merged.is_dir():
        return [merged]
    return []


def format_align(value: int | None) -> str:
    if value is None:
        return "-"
    kb = value // 1024
    return f"0x{value:x} ({kb} KB)"


def print_table(results: list[ElfCheckResult]) -> None:
    headers = ("Source", "ABI", "Library", "Arch", "Min p_align", "Status", "Detail")
    rows = [
        (
            r.source,
            r.abi,
            r.library,
            r.arch,
            format_align(r.min_pt_load_align),
            r.status,
            r.detail,
        )
        for r in results
    ]
    widths = [len(h) for h in headers]
    for row in rows:
        for idx, cell in enumerate(row):
            widths[idx] = max(widths[idx], len(cell))

    def fmt_row(cols: tuple[str, ...]) -> str:
        return " | ".join(col.ljust(widths[i]) for i, col in enumerate(cols))

    print(fmt_row(headers))
    print("-+-".join("-" * w for w in widths))
    for row in rows:
        print(fmt_row(row))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Verify Android 64-bit ELF shared libraries have 16 KB (0x4000) PT_LOAD alignment.",
    )
    parser.add_argument(
        "targets",
        nargs="*",
        help="Paths to .apk, .aab, .so, or directory containing .so files. Auto-discovers build outputs if omitted.",
    )
    parser.add_argument(
        "--allow-empty",
        action="store_true",
        help="Exit 0 even if no 64-bit ELF libraries are found.",
    )
    args = parser.parse_args(argv)

    script_mobile_root = pathlib.Path(__file__).resolve().parent.parent
    if args.targets:
        targets = [pathlib.Path(t) for t in args.targets]
    else:
        targets = discover_default_targets(script_mobile_root)
        if not targets:
            print(
                f"ERROR: No target paths supplied and no Android build outputs found under {script_mobile_root / 'build'}.",
                file=sys.stderr,
            )
            return 2

    all_results: list[ElfCheckResult] = []
    for target in targets:
        try:
            all_results.extend(inspect_target(target))
        except (FileNotFoundError, ValueError, zipfile.BadZipFile) as exc:
            print(f"ERROR: {exc}", file=sys.stderr)
            return 2

    if not all_results:
        msg = "No .so libraries found in specified targets."
        if args.allow_empty:
            print(f"WARN: {msg}")
            return 0
        print(f"ERROR: {msg}", file=sys.stderr)
        return 1

    print_table(all_results)

    checked_64 = [r for r in all_results if r.status in {"PASS", "FAIL"}]
    failures = [r for r in all_results if r.status == "FAIL"]
    skipped = [r for r in all_results if r.status == "SKIP"]

    print(
        f"\nSummary: {len(checked_64)} 64-bit libs checked, "
        f"{len(checked_64) - len(failures)} passed, {len(failures)} failed, "
        f"{len(skipped)} 32-bit skipped."
    )

    if not checked_64 and not args.allow_empty:
        print("ERROR: Zero 64-bit native libraries were inspected.", file=sys.stderr)
        return 1

    if failures:
        print("FAIL: One or more 64-bit native libraries are NOT 16 KB page-size aligned.", file=sys.stderr)
        return 1

    print("PASS: All 64-bit native libraries satisfy Android 15/16 16 KB ELF alignment (p_align >= 0x4000).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
