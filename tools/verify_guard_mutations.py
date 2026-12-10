#!/usr/bin/env python3
"""Prove selected guard regressions with passing controls and specific failures.

Every scenario first runs a valid baseline, changes one input, and requires the
expected rule with exit 1. Usage/setup/compiler errors never count as kills.
MUT-08 executes the real allergy parser with a behavioral regression harness;
it does not claim exhaustive mutation coverage of all runtime safety guards.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import os
import pathlib
import shutil
import struct
import subprocess
import sys
import tempfile

def _build_elf64_with_align(p_align: int) -> bytes:
    """Construct a minimal valid 64-bit little-endian ARM64 ELF binary with PT_LOAD and PT_GNU_RELRO headers."""
    e_ident = b"\x7fELF" + bytes([2, 1, 1, 0]) + b"\x00" * 8
    # Elf64_Ehdr after e_ident (16B): H H I Q Q Q I H H H H H H (48B) -> total 64B
    ehdr_rest = struct.pack(
        "<HHIQQQIHHHHHH",
        3,  # ET_DYN
        183,  # EM_AARCH64
        1,  # EV_CURRENT
        0,  # e_entry
        64,  # e_phoff
        0,  # e_shoff
        0,  # e_flags
        64,  # e_ehsize
        56,  # e_phentsize
        2,  # e_phnum (PT_LOAD + PT_GNU_RELRO)
        64,  # e_shentsize
        0,  # e_shnum
        0,  # e_shstrndx
    )
    # Elf64_Phdr: I I Q Q Q Q Q Q (56B each)
    phdr_load = struct.pack(
        "<IIQQQQQQ",
        1,  # PT_LOAD
        5,  # PF_R | PF_X
        0,  # p_offset
        0,  # p_vaddr
        0,  # p_paddr
        176,  # p_filesz
        176,  # p_memsz
        p_align,
    )
    phdr_relro = struct.pack(
        "<IIQQQQQQ",
        0x6474E552,  # PT_GNU_RELRO
        4,  # PF_R
        0,
        0,
        0,
        64,
        64,
        1,
    )
    return e_ident + ehdr_rest + phdr_load + phdr_relro



def _run(command: list[str], cwd: pathlib.Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(command, cwd=cwd, capture_output=True, text=True, check=False, timeout=180,
                          env={**os.environ, "CI": "true", "BOT": "true"})


def classify_pair(good: subprocess.CompletedProcess[str], bad: subprocess.CompletedProcess[str],
                  rule: str) -> str | None:
    """Return a reason when a pair is not evidence of a killed mutation."""
    if good.returncode != 0:
        return f"positive control failed (exit {good.returncode})"
    output = bad.stdout + bad.stderr
    if bad.returncode != 1:
        return f"mutation exit {bad.returncode}, expected rule failure exit 1"
    setup_errors = ("unrecognized arguments", "Traceback (most recent call last)",
                    "Error: Couldn't resolve", "Compilation failed", "Error when reading")
    if any(marker in output for marker in setup_errors):
        return "tool/setup/compiler error is not a mutation kill"
    if rule not in output:
        return f"expected diagnostic {rule!r} was not observed"
    return None


def _copy(root: pathlib.Path, target: pathlib.Path, paths: list[str]) -> None:
    for relative in paths:
        src, dest = root / relative, target / relative
        if not src.exists() and relative.startswith(".github/"):
            src = root.parent / relative
        dest.parent.mkdir(parents=True, exist_ok=True)
        if src.is_dir():
            shutil.copytree(src, dest, dirs_exist_ok=True)
        else:
            shutil.copy2(src, dest)


def verify_guard_mutations(mobile_root: pathlib.Path) -> tuple[list[str], list[str]]:
    killed, failures = [], []
    tool_dir = mobile_root / "tools"
    python = sys.executable
    dart = shutil.which("dart")
    with tempfile.TemporaryDirectory(prefix="kindexa_guard_mut_") as directory:
        tmp = pathlib.Path(directory)

        def check(label: str, command: list[str], cwd: pathlib.Path, mutate, rule: str) -> None:
            try:
                good = _run(command, cwd)
                if good.returncode != 0:
                    failures.append(f"{label}: positive control failed (exit {good.returncode})")
                    return
                mutate()
                bad = _run(command, cwd)
                reason = classify_pair(good, bad, rule)
                (failures if reason else killed).append(f"{label}: {reason}" if reason else label)
            except (OSError, subprocess.TimeoutExpired) as exc:
                failures.append(f"{label}: tool execution error ({type(exc).__name__})")

        # The scanner derives its root from cwd/git; do not pass unsupported --root.
        secret = tmp / "secret"
        (secret / "lib").mkdir(parents=True)
        _run(["git", "init", "--quiet"], secret)
        sample = secret / "lib/probe.dart"
        sample.write_text("const fixture = 'synthetic public value';\n")
        check("MUT-01(secret)", [python, str(tool_dir / "scan_secrets.py")], secret,
              lambda: sample.write_text('const fixture = "-----BEGIN ' + 'RSA PRIVATE KEY-----";\n'), "SEC-002")

        provenance = tmp / "provenance"
        _copy(mobile_root, provenance, ["pubspec.yaml", "lib/core/config/app_build_info.dart",
              "android/app/build.gradle.kts", "ios/Runner/Info.plist", "ios/Podfile",
              "ios/Runner.xcodeproj/project.pbxproj", ".github/workflows"])
        workflow = provenance / ".github/workflows/mobile-quality-gates.yml"
        check("MUT-02(sdk-floor)", [python, str(tool_dir / "verify_version_provenance.py"),
              "--mobile-root", str(provenance), "--git-sha", "a" * 40], mobile_root,
              lambda: workflow.write_text(workflow.read_text().replace("3.47.9", "3.47.2")), "3.47.2")

        supply = tmp / "supply"
        _copy(mobile_root, supply, ["tools/verify_supply_chain.py", ".github/workflows", ".github/dependabot.yml",
              "android/gradle/wrapper/gradle-wrapper.properties", "pubspec.lock", "ios/Podfile.lock",
              "tools/asset_pipeline/requirements.lock", "tools/asset_pipeline/package-lock.json", "assets/fonts/OFL.txt"])
        _run(["git", "init", "--quiet"], supply)
        lock = supply / "pubspec.lock"
        check("MUT-03(supply-chain)", [python, str(supply / "tools/verify_supply_chain.py")], supply,
              lambda: lock.write_text(lock.read_text().replace("source: hosted", "source: git", 1)), "[SC-005]")

        # Every configured feature and tier is present in the positive fixture.
        coverage = tmp / "coverage.lcov"
        baseline = json.loads((tool_dir / "coverage_baseline.json").read_text())
        contents = "".join(f"SF:lib/features/{feature}/data/probe.dart\nDA:1,1\nLF:1\nLH:1\nend_of_record\n"
                           for feature in baseline["features"])
        coverage.write_text(contents)
        check("MUT-04(coverage)", [python, str(tool_dir / "verify_coverage_ratchet.py"), "--lcov", str(coverage),
              "--baseline", str(tool_dir / "coverage_baseline.json")], mobile_root,
              lambda: coverage.write_text(contents.replace("DA:1,1", "DA:1,0", 1).replace("LH:1", "LH:0", 1)),
              "accounting_ops")

        module_spec = importlib.util.spec_from_file_location("doc_inventory", tool_dir / "verify_doc_inventory.py")
        assert module_spec is not None and module_spec.loader is not None
        inventory = importlib.util.module_from_spec(module_spec)
        module_spec.loader.exec_module(inventory)
        docs = inventory._build_fixture(tmp / "inventory")
        debt = docs / "tools/quality_baseline.json"
        check("MUT-05(structural-debt)", [python, str(tool_dir / "verify_doc_inventory.py"), "--root", str(docs)],
              mobile_root, lambda: debt.write_text(json.dumps({"version": 2, "entries": {"bloc-handler-count::probe": 13}})),
              "entries=1 exceeds ceiling 0")

        elf = tmp / "arm64-v8a/probe.so"
        elf.parent.mkdir()
        elf.write_bytes(_build_elf64_with_align(0x4000))
        check("MUT-06(elf-alignment)", [python, str(tool_dir / "check_16kb_elf.py"), str(elf)], mobile_root,
              lambda: elf.write_bytes(_build_elf64_with_align(0x1000)), "0x1000")

        if dart is None:
            failures.append("MUT-07/08: Dart unavailable (NOT_RUN, never counted as killed)")
            return killed, failures
        architecture = tmp / "architecture"
        (architecture / "lib").mkdir(parents=True)
        probe = architecture / "lib/probe.dart"
        probe.write_text("class Probe {}\n")
        check("MUT-07(architecture)", [dart, str(tool_dir / "check_architecture.dart"), "--root", str(architecture)],
              mobile_root, lambda: probe.write_text("class Probe extends Cubit<int> {}\n"), "CUBIT")

        runtime = tmp / "runtime"
        _copy(mobile_root, runtime, ["lib/core/network/allergy_safety_parser.dart", "lib/core/network/api_response.dart",
              "lib/core/errors/app_exception.dart", "lib/core/errors/failure.dart"])
        harness = runtime / "probe.dart"
        harness.write_text("""import 'dart:io';
import 'lib/core/network/allergy_safety_parser.dart';
import 'lib/core/errors/app_exception.dart';
import 'lib/core/errors/failure.dart';
void main() {
  try {
    AllergySafetyParser.parseStrictSeverity('synthetic-invalid-severity');
  } on AppException catch (error) {
    if (error.failure is MalformedResponseFailure) return;
    rethrow;
  }
  stderr.writeln('MUT-08 expected MalformedResponseFailure for invalid severity');
  exitCode = 1;
}
""")
        parser_file = runtime / "lib/core/network/allergy_safety_parser.dart"
        original = parser_file.read_text()
        guard = """    throw AppException(MalformedResponseFailure(message: 'Unrecognized $context: "$raw"'));"""
        if original.count(guard) != 1:
            failures.append("MUT-08: mutation site changed (setup failure)")
        else:
            check("MUT-08(allergy-runtime)", [dart, f"--packages={mobile_root / '.dart_tool/package_config.json'}", str(harness)],
                  mobile_root, lambda: parser_file.write_text(original.replace(guard, "    return 'moderate';", 1)),
                  "MUT-08 expected MalformedResponseFailure")
    return killed, failures


def run_self_test() -> int:
    def result(code: int, output: str = "") -> subprocess.CompletedProcess[str]:
        return subprocess.CompletedProcess([], code, output, "")
    assert classify_pair(result(0), result(1, "RULE"), "RULE") is None
    for good, bad in [(result(1), result(1, "RULE")), (result(0), result(2, "RULE")),
                      (result(0), result(0, "RULE")), (result(0), result(1, "OTHER")),
                      (result(0), result(1, "RULE unrecognized arguments")),
                      (result(0), result(1, "RULE Compilation failed"))]:
        assert classify_pair(good, bad, "RULE") is not None
    print("PASS mutation classifier: valid kill and six false-positive controls")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=str(pathlib.Path(__file__).resolve().parent.parent))
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return run_self_test()
    killed, failures = verify_guard_mutations(pathlib.Path(args.root).resolve())
    for label in killed:
        print(f"KILLED {label} (positive control PASS, specific negative rule observed)")
    for failure in failures:
        print(f"FAIL {failure}", file=sys.stderr)
    print(f"Selected mutation evidence: {len(killed)}/8 killed, {len(failures)} incomplete/failed")
    return int(bool(failures))


if __name__ == "__main__":
    raise SystemExit(main())
