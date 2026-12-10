#!/usr/bin/env python3
"""4-Tier + 28-Feature LCOV Coverage Ratchet Gate for Kindexa Mobile (HN9-015 / FR-015).

Computes and enforces non-regressing line-coverage floors across:
  1. total            — All instrumented files under lib/ (including generated l10n)
  2. handwritten      — All lib/ files excluding lib/l10n/gen/ and *.g.dart
  3. domain_data_bloc — Business logic, repositories, mappers, BLoCs, core network/storage/session/diagnostics, AppConfig & RouteGuard
  4. critical_paths   — High-risk auth, secure storage, network/parsers, diagnostics, route guard, pickups, students,
                        full notifications (domain/data/presentation), and accounting_ops/guard_ops/kitchen_ops data+BLoC (KX-14)
  5. features[28]     — Every live feature directory under lib/features/<feature>/ (1:1 directory parity enforced)

Usage:
  python3 tools/verify_coverage_ratchet.py --self-test
  python3 tools/verify_coverage_ratchet.py --lcov coverage/lcov.info --baseline tools/coverage_baseline.json
"""

from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys
import tempfile
from typing import Dict, Iterable, List, Tuple

GENERATED_PREFIXES = ("lib/l10n/gen/",)
GENERATED_SUFFIXES = (".g.dart",)

DOMAIN_DATA_BLOC_PREFIXES = (
    "lib/core/network/",
    "lib/core/storage/",
    "lib/core/session/",
    "lib/core/errors/",
    "lib/core/diagnostics/",
    "lib/app/config/app_config.dart",
    "lib/app/router/route_guard.dart",
)

CRITICAL_PATH_PREFIXES = (
    "lib/core/storage/",
    "lib/core/network/",
    "lib/core/session/",
    "lib/core/diagnostics/",
    "lib/app/config/app_config.dart",
    "lib/app/router/route_guard.dart",
    "lib/features/auth/",
    "lib/features/pickups/",
    "lib/features/students/",
    "lib/features/notifications/",
    "lib/features/accounting_ops/data/",
    "lib/features/accounting_ops/presentation/bloc/",
    "lib/features/guard_ops/data/",
    "lib/features/guard_ops/presentation/bloc/",
    "lib/features/kitchen_ops/data/",
    "lib/features/kitchen_ops/presentation/bloc/",
)


def normalize_lib_path(raw_sf: str) -> str | None:
    path = raw_sf.strip().replace("\\", "/")
    if path.startswith("lib/"):
        return path
    marker = "/lib/"
    idx = path.rfind(marker)
    if idx != -1:
        return "lib/" + path[idx + len(marker) :]
    if path.startswith("mobile/lib/"):
        return path[len("mobile/") :]
    return None


def is_handwritten(rel_path: str) -> bool:
    if any(rel_path.startswith(p) for p in GENERATED_PREFIXES):
        return False
    if any(rel_path.endswith(s) for s in GENERATED_SUFFIXES):
        return False
    return True


def is_domain_data_bloc(rel_path: str) -> bool:
    if not is_handwritten(rel_path):
        return False
    if any(seg in rel_path for seg in ("/domain/", "/data/", "/bloc/")):
        return True
    return any(rel_path.startswith(p) for p in DOMAIN_DATA_BLOC_PREFIXES)


def is_critical_path(rel_path: str) -> bool:
    if not is_handwritten(rel_path):
        return False
    return any(rel_path.startswith(p) for p in CRITICAL_PATH_PREFIXES)


def parse_lcov(lcov_text: str) -> Dict[str, Tuple[int, int]]:
    """Merge DA line IDs per normalized source file, including repeated TN/SF records.

    A summary-only record cannot be combined with another record of the same
    file: LF/LH counts do not identify which lines overlap. Reject that input
    instead of silently double-counting or inventing a union.
    """
    file_lines: Dict[str, Dict[int, int]] = {}
    summaries: Dict[str, Tuple[int, int]] = {}
    current_sf: str | None = None
    da_map: Dict[int, int] = {}
    explicit_lf: int | None = None
    explicit_lh: int | None = None

    def flush() -> None:
        nonlocal current_sf, da_map, explicit_lf, explicit_lh
        if current_sf is not None:
            if da_map:
                if current_sf in summaries:
                    raise ValueError(
                        f"Cannot merge duplicate SF '{current_sf}': a summary-only record has no DA line IDs."
                    )
                merged = file_lines.setdefault(current_sf, {})
                for line_no, hits in da_map.items():
                    merged[line_no] = max(merged.get(line_no, 0), hits)
            else:
                if current_sf in summaries or current_sf in file_lines:
                    raise ValueError(
                        f"Cannot merge duplicate SF '{current_sf}': a summary-only record has no DA line IDs."
                    )
                lf = explicit_lf or 0
                lh = explicit_lh or 0
                summaries[current_sf] = (lh, lf)
        current_sf = None
        da_map = {}
        explicit_lf = None
        explicit_lh = None

    for raw_line in lcov_text.splitlines():
        line = raw_line.strip()
        if line.startswith("SF:"):
            flush()
            current_sf = normalize_lib_path(line[3:])
        elif line.startswith("DA:") and current_sf is not None:
            parts = line[3:].split(",")
            if len(parts) >= 2:
                try:
                    line_no = int(parts[0])
                    hits = int(parts[1])
                    da_map[line_no] = max(da_map.get(line_no, 0), hits)
                except ValueError:
                    pass
        elif line.startswith("LF:") and current_sf is not None:
            try:
                explicit_lf = int(line[3:])
            except ValueError:
                pass
        elif line.startswith("LH:") and current_sf is not None:
            try:
                explicit_lh = int(line[3:])
            except ValueError:
                pass
        elif line == "end_of_record":
            flush()
    flush()
    records = dict(summaries)
    for path, lines in file_lines.items():
        records[path] = (sum(1 for hits in lines.values() if hits > 0), len(lines))
    return records


def summarize_bucket(items: Iterable[Tuple[int, int]]) -> Dict[str, float | int]:
    lh = 0
    lf = 0
    for hit, found in items:
        lh += hit
        lf += found
    pct = round((lh / lf * 100.0), 2) if lf > 0 else 0.0
    return {"lh": lh, "lf": lf, "pct": pct}


def evaluate_coverage(
    records: Dict[str, Tuple[int, int]],
    baseline: Dict[str, object],
    live_features: List[str],
) -> Tuple[Dict[str, object], List[str]]:
    errors: List[str] = []
    if not records:
        return {}, ["LCOV report contains zero lib/ coverage records."]

    tier_floors = baseline.get("tiers")
    feature_floors = baseline.get("features")
    if not isinstance(tier_floors, dict) or not isinstance(feature_floors, dict):
        return {}, ["Invalid baseline schema: expected 'tiers' and 'features' objects."]

    baseline_features = sorted(feature_floors.keys())
    expected_features = sorted(live_features)
    if baseline_features != expected_features:
        missing = sorted(set(expected_features) - set(baseline_features))
        extra = sorted(set(baseline_features) - set(expected_features))
        errors.append(
            f"Feature inventory mismatch between lib/features/ and baseline: missing={missing}, extra={extra}"
        )

    tiers_measured = {
        "total": summarize_bucket(records.values()),
        "handwritten": summarize_bucket(v for k, v in records.items() if is_handwritten(k)),
        "domain_data_bloc": summarize_bucket(v for k, v in records.items() if is_domain_data_bloc(k)),
        "critical_paths": summarize_bucket(v for k, v in records.items() if is_critical_path(k)),
    }

    for tier_name in ("total", "handwritten", "domain_data_bloc", "critical_paths"):
        if tier_name not in tier_floors:
            errors.append(f"Missing tier floor '{tier_name}' in baseline.")
            continue
        floor = float(tier_floors[tier_name])
        actual = float(tiers_measured[tier_name]["pct"])
        if actual + 1e-6 < floor:
            errors.append(
                f"Tier '{tier_name}' coverage {actual:.2f}% ({tiers_measured[tier_name]['lh']}/"
                f"{tiers_measured[tier_name]['lf']}) dropped below ratchet floor {floor:.2f}%."
            )

    features_measured: Dict[str, Dict[str, float | int]] = {}
    for feat in expected_features:
        prefix = f"lib/features/{feat}/"
        summary = summarize_bucket(v for k, v in records.items() if k.startswith(prefix))
        features_measured[feat] = summary
        if feat in feature_floors:
            floor = float(feature_floors[feat])
            actual = float(summary["pct"])
            if summary["lf"] == 0:
                errors.append(f"Feature '{feat}' has 0 instrumented lines in LCOV (untested feature).")
            elif actual + 1e-6 < floor:
                errors.append(
                    f"Feature '{feat}' coverage {actual:.2f}% ({summary['lh']}/{summary['lf']}) "
                    f"dropped below ratchet floor {floor:.2f}%."
                )

    risk_features = (
        "guard_ops",
        "accounting_ops",
        "kitchen_ops",
        "notifications",
        "health",
        "nutrition",
        "classrooms",
    )
    safety_money = summarize_bucket(
        value
        for path, value in records.items()
        if any(path.startswith(f"lib/features/{feature}/") for feature in risk_features)
    )
    report = {
        "tiers": tiers_measured,
        "features": features_measured,
        "risk_domains": {
            "safety_money_features": list(risk_features),
            "safety_money": safety_money,
            "note": (
                "Additional transparent denominator, reported separately from the historical critical_paths tier. "
                "Existing per-feature ratchets remain enforced; this is not a 90% critical-path claim."
            ),
        },
    }
    return report, errors


def run_self_test() -> int:
    sample_lcov = "\n".join(
        [
            "SF:lib/l10n/gen/app_localizations_vi.dart",
            "DA:1,1",
            "DA:2,0",
            "DA:3,0",
            "DA:4,0",
            "end_of_record",
            "SF:/workspace/mobile/lib/core/storage/token_storage.dart",
            "DA:1,1",
            "DA:2,1",
            "DA:3,1",
            "DA:4,1",
            "end_of_record",
            "SF:mobile/lib/features/auth/presentation/bloc/auth_bloc.dart",
            "DA:1,1",
            "DA:2,1",
            "DA:3,1",
            "DA:4,0",
            "end_of_record",
            "SF:lib/features/hr_ops/presentation/pages/hr_home_page.dart",
            "DA:1,1",
            "DA:2,1",
            "DA:3,0",
            "DA:4,0",
            "end_of_record",
        ]
    )
    records = parse_lcov(sample_lcov)
    valid_baseline = {
        "tiers": {
            "total": 55.0,
            "handwritten": 70.0,
            "domain_data_bloc": 85.0,
            "critical_paths": 85.0,
        },
        "features": {
            "auth": 75.0,
            "hr_ops": 50.0,
        },
    }
    _, ok_errors = evaluate_coverage(records, valid_baseline, ["auth", "hr_ops"])
    if ok_errors:
        print(f"FAIL [self-test valid fixture]: unexpected errors {ok_errors}", file=sys.stderr)
        return 1

    # Tamper fixtures:
    tampered_cases = [
        ("total floor breach", {**valid_baseline, "tiers": {**valid_baseline["tiers"], "total": 90.0}}, ["auth", "hr_ops"]),
        (
            "handwritten floor breach",
            {**valid_baseline, "tiers": {**valid_baseline["tiers"], "handwritten": 95.0}},
            ["auth", "hr_ops"],
        ),
        (
            "domain_data_bloc floor breach",
            {**valid_baseline, "tiers": {**valid_baseline["tiers"], "domain_data_bloc": 95.0}},
            ["auth", "hr_ops"],
        ),
        (
            "critical_paths floor breach",
            {**valid_baseline, "tiers": {**valid_baseline["tiers"], "critical_paths": 95.0}},
            ["auth", "hr_ops"],
        ),
        (
            "per-feature floor breach",
            {**valid_baseline, "features": {"auth": 75.0, "hr_ops": 55.0}},
            ["auth", "hr_ops"],
        ),
        ("missing live feature in baseline", valid_baseline, ["auth", "hr_ops", "pickups"]),
    ]
    for label, bad_baseline, feats in tampered_cases:
        _, errs = evaluate_coverage(records, bad_baseline, feats)
        if not errs:
            print(f"FAIL [self-test]: expected failure for '{label}'", file=sys.stderr)
            return 1

    source = "lib/features/auth/data/probe.dart"

    def trace(body: str, path: str = source) -> str:
        return f"SF:{path}\n{body}\nend_of_record\n"

    merge_cases = [
        (
            "duplicate line is hit by either test name",
            "TN:first\n" + trace("DA:10,0") + "TN:second\n" + trace("DA:10,1", "/workspace/mobile/" + source),
            (1, 1),
        ),
        ("disjoint line IDs", trace("DA:10,1") + trace("DA:20,0"), (1, 2)),
        (
            "overlapping and disjoint line IDs",
            trace("DA:10,1\nDA:20,0") + trace("DA:10,0\nDA:30,1", "mobile/" + source),
            (2, 3),
        ),
        ("unique summary-only record", trace("LF:3\nLH:2"), (2, 3)),
    ]
    for label, fixture, expected in merge_cases:
        actual = parse_lcov(fixture)
        if actual != {source: expected}:
            print(f"FAIL [self-test {label}]: {actual}, expected {expected}", file=sys.stderr)
            return 1

    summary = trace("LF:2\nLH:1")
    ambiguous_cases = [
        summary + summary,
        summary + trace("DA:10,1", "/workspace/mobile/" + source),
        trace("DA:10,1") + summary,
    ]
    for fixture in ambiguous_cases:
        try:
            parse_lcov(fixture)
        except ValueError as error:
            if "summary-only" in str(error):
                continue
        print("FAIL [self-test]: ambiguous duplicate summary must raise ValueError", file=sys.stderr)
        return 1

    with tempfile.TemporaryDirectory(prefix="kindexa_lcov_self_test_") as directory:
        root = pathlib.Path(directory)
        lcov = root / "ambiguous.info"
        lcov.write_text(ambiguous_cases[0], encoding="utf-8")
        baseline_file = root / "baseline.json"
        baseline_file.write_text(json.dumps(valid_baseline), encoding="utf-8")
        features = root / "features"
        for feature in valid_baseline["features"]:
            (features / feature).mkdir(parents=True)
        cli = subprocess.run(
            [
                sys.executable, __file__, "--lcov", str(lcov),
                "--baseline", str(baseline_file), "--features-dir", str(features),
            ],
            capture_output=True,
            text=True,
            check=False,
            timeout=10,
        )
        if cli.returncode != 1 or "summary-only" not in cli.stderr or "Traceback" in cli.stderr:
            print("FAIL [self-test]: ambiguous CLI input must exit 1 with a normal FAIL diagnostic", file=sys.stderr)
            return 1

    print(
        "PASS [verify_coverage_ratchet --self-test]: 1 valid baseline, 6 floor regressions, "
        "4 merge fixtures, 3 ambiguous summaries and 1 CLI error fixture verified."
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify 4-tier + 28-feature LCOV coverage ratchet.")
    parser.add_argument("--self-test", action="store_true", help="Run internal self-tests and exit.")
    parser.add_argument("--lcov", default="coverage/lcov.info", help="Path to lcov.info")
    parser.add_argument("--baseline", default="tools/coverage_baseline.json", help="Path to coverage_baseline.json")
    parser.add_argument("--features-dir", default="lib/features", help="Path to lib/features directory")
    parser.add_argument("--json-out", default=None, help="Optional path to write measured JSON report")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    lcov_path = pathlib.Path(args.lcov)
    baseline_path = pathlib.Path(args.baseline)
    features_dir = pathlib.Path(args.features_dir)

    if not lcov_path.is_file():
        print(f"FAIL [verify_coverage_ratchet]: Missing LCOV file: {lcov_path}", file=sys.stderr)
        return 1
    if not baseline_path.is_file():
        print(f"FAIL [verify_coverage_ratchet]: Missing baseline file: {baseline_path}", file=sys.stderr)
        return 1
    if not features_dir.is_dir():
        print(f"FAIL [verify_coverage_ratchet]: Missing features directory: {features_dir}", file=sys.stderr)
        return 1

    live_features = sorted(p.name for p in features_dir.iterdir() if p.is_dir() and not p.name.startswith("."))
    try:
        records = parse_lcov(lcov_path.read_text(encoding="utf-8"))
    except ValueError as error:
        print(f"FAIL [verify_coverage_ratchet]: {error}", file=sys.stderr)
        return 1
    baseline = json.loads(baseline_path.read_text(encoding="utf-8"))

    report, errors = evaluate_coverage(records, baseline, live_features)
    if args.json_out and report:
        out_path = pathlib.Path(args.json_out)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    if report:
        tier_floors = baseline.get("tiers", {})
        print("=== LCOV Coverage Ratchet Summary (4 Tiers) ===")
        for tier_key in ("total", "handwritten", "domain_data_bloc", "critical_paths"):
            t = report["tiers"][tier_key]
            floor = float(tier_floors.get(tier_key, 0.0))
            print(f"  {tier_key:<18}: {t['lh']:>5}/{t['lf']:<5} = {t['pct']:>6.2f}%  (floor >= {floor:.2f}%)")
        risk = report["risk_domains"]["safety_money"]
        print(f"=== Additional safety/money scope: {risk['lh']}/{risk['lf']} = {risk['pct']:.2f}% ===")
        print(
            "    guard_ops + accounting_ops + kitchen_ops + notifications + health + nutrition + classrooms; "
            "individual feature floors below apply."
        )
        print(f"=== Per-Feature Coverage ({len(live_features)} features) ===")
        feat_floors = baseline.get("features", {})
        for feat in live_features:
            f = report["features"][feat]
            floor = float(feat_floors.get(feat, 0.0))
            print(f"  {feat:<18}: {f['lh']:>5}/{f['lf']:<5} = {f['pct']:>6.2f}%  (floor >= {floor:.2f}%)")

    if errors:
        for err in errors:
            print(f"FAIL [verify_coverage_ratchet]: {err}", file=sys.stderr)
        return 1

    print(
        f"PASS [verify_coverage_ratchet]: All 4 tiers and {len(live_features)}/28 features meet or exceed ratchet floors."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
