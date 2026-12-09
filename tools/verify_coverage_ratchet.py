#!/usr/bin/env python3
"""4-Tier + 28-Feature LCOV Coverage Ratchet Gate for Kindexa Mobile (HN9-015 / FR-015).

Computes and enforces non-regressing line-coverage floors across:
  1. total            — All instrumented files under lib/ (including generated l10n)
  2. handwritten      — All lib/ files excluding lib/l10n/gen/ and *.g.dart
  3. domain_data_bloc — Business logic, repositories, mappers, BLoCs, core network/storage/session/diagnostics, AppConfig & RouteGuard
  4. critical_paths   — High-risk auth, secure storage, network/parsers, diagnostics, route guard, pickups, students, push domain/data
  5. features[28]     — Every live feature directory under lib/features/<feature>/ (1:1 directory parity enforced)

Usage:
  python3 tools/verify_coverage_ratchet.py --self-test
  python3 tools/verify_coverage_ratchet.py --lcov coverage/lcov.info --baseline tools/coverage_baseline.json
"""

from __future__ import annotations

import argparse
import json
import pathlib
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
    "lib/features/notifications/domain/",
    "lib/features/notifications/data/",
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
    """Returns mapping of normalized lib/ path -> (lines_hit, lines_found)."""
    records: Dict[str, Tuple[int, int]] = {}
    current_sf: str | None = None
    da_map: Dict[int, int] = {}
    explicit_lf: int | None = None
    explicit_lh: int | None = None

    def flush() -> None:
        nonlocal current_sf, da_map, explicit_lf, explicit_lh
        if current_sf is not None:
            if da_map:
                lf = len(da_map)
                lh = sum(1 for hits in da_map.values() if hits > 0)
            else:
                lf = explicit_lf or 0
                lh = explicit_lh or 0
            prev_lh, prev_lf = records.get(current_sf, (0, 0))
            records[current_sf] = (prev_lh + lh, prev_lf + lf)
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

    report = {"tiers": tiers_measured, "features": features_measured}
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

    print("PASS [verify_coverage_ratchet --self-test]: 1/1 valid & 6/6 regression fixtures verified.")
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
    records = parse_lcov(lcov_path.read_text(encoding="utf-8"))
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
