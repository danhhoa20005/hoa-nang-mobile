#!/usr/bin/env bash
# Kiểm tra giới hạn số dòng file Dart viết tay (cảnh báo >250, lỗi >350)
# và chạy kiểm tra kiến trúc / phụ thuộc vòng / Cubit / print / ignore.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
while IFS= read -r f; do
  n=$(wc -l < "$f" | tr -d ' ')
  if [ "$n" -gt 350 ]; then echo "ERROR  $n  $f"; fail=1
  elif [ "$n" -gt 250 ]; then echo "WARN   $n  $f"; fi
done < <(find lib -name '*.dart' -not -path 'lib/l10n/gen/*')
# Kiểm tra kiến trúc toàn diện (Clean Architecture, 0 cycle, 0 Cubit, 0 print, 0 ignore, 0 catch rỗng).
if ! dart run tools/check_architecture.dart; then fail=1; fi
exit $fail
