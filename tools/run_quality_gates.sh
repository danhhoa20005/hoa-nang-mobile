#!/usr/bin/env bash
# Cổng Chất lượng Tự động hợp nhất cho School Mobile (Flutter 3.44.4 / Dart 3.12.2).
# Sử dụng:
#   bash tools/run_quality_gates.sh --fast   # Format, strict analyze, kiến trúc, metrics ratchet
#   bash tools/run_quality_gates.sh --full   # Toàn bộ cổng tĩnh + kiểm tra l10n + toàn bộ flutter test
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="${1:---fast}"
if [[ "$MODE" != "--fast" && "$MODE" != "--full" ]]; then
  echo "Usage: bash tools/run_quality_gates.sh [--fast|--full]" >&2
  exit 2
fi

echo "=== [1/5] Dart Format Check (page_width=120) ==="
dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools

if [[ "$MODE" == "--full" ]]; then
  echo "=== [1b] L10n ARB Sync Check ==="
  dart run tools/merge_arb.dart
  flutter gen-l10n
fi

echo "=== [2/5] Flutter Static Analysis (strict + VGA 10.3.0) ==="
flutter analyze --fatal-infos --fatal-warnings

echo "=== [3/5] Architecture, Zero-Cubit, BLoC & Security Static Gate ==="
dart run tools/check_architecture.dart

echo "=== [4/5] File Size (<=350) & Quality Metrics Baseline Ratchet ==="
dart run tools/check_quality_metrics.dart

if [[ "$MODE" == "--full" ]]; then
  echo "=== [5/5] Full Flutter Test Suite ==="
  flutter test -r compact
else
  echo "=== [5/5] Fast mode complete (run --full before PR/handover to execute flutter test) ==="
fi

echo "PASS: All quality gates ($MODE) succeeded."
