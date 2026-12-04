#!/usr/bin/env bash
# Báo cáo advisory độ dài file Dart viết tay (>250 / >350 chỉ để tham khảo review, KHÔNG lỗi cứng)
# đồng thời thực thi cổng Clean Architecture / Zero-Cubit / BLoC / Bảo mật và Structural Metrics Ratchet.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
advisory_250=0
advisory_350=0
while IFS= read -r f; do
  n=$(wc -l < "$f" | tr -d ' ')
  if [ "$n" -gt 350 ]; then
    echo "ADVISORY (>350)  $n  $f"
    advisory_350=$((advisory_350 + 1))
  elif [ "$n" -gt 250 ]; then
    advisory_250=$((advisory_250 + 1))
  fi
done < <(find lib -name '*.dart' -not -path 'lib/l10n/gen/*' -not -name '*.g.dart' -not -name '*.freezed.dart')
echo "File length advisory summary (non-blocking): $advisory_350 files >350 lines, $advisory_250 files 251-350 lines."

if ! dart run tools/check_architecture.dart; then fail=1; fi
if ! dart run tools/check_quality_metrics.dart; then fail=1; fi
exit $fail
