#!/usr/bin/env bash
# Kiểm tra giới hạn số dòng file Dart viết tay (cảnh báo >250, lỗi cứng >350),
# kiến trúc Clean Architecture / Zero-Cubit / BLoC / Bảo mật và Metrics Ratchet.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
while IFS= read -r f; do
  n=$(wc -l < "$f" | tr -d ' ')
  if [ "$n" -gt 350 ]; then echo "ERROR  $n  $f"; fail=1
  elif [ "$n" -gt 250 ]; then echo "WARN   $n  $f"; fi
done < <(find lib -name '*.dart' -not -path 'lib/l10n/gen/*' -not -name '*.g.dart' -not -name '*.freezed.dart')

if ! dart run tools/check_architecture.dart; then fail=1; fi
if ! dart run tools/check_quality_metrics.dart; then fail=1; fi
exit $fail
