#!/usr/bin/env bash
# Kiểm tra giới hạn số dòng file Dart viết tay (cảnh báo >250, lỗi >350).
# Bỏ qua mã sinh tự động trong lib/l10n/gen.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
while IFS= read -r f; do
  n=$(wc -l < "$f" | tr -d ' ')
  if [ "$n" -gt 350 ]; then echo "ERROR  $n  $f"; fail=1
  elif [ "$n" -gt 250 ]; then echo "WARN   $n  $f"; fi
done < <(find lib -name '*.dart' -not -path 'lib/l10n/gen/*')
# Cấm Cubit trong mã nguồn.
if grep -rnE "extends\s+Cubit|Cubit<" lib test >/dev/null; then echo "ERROR  phát hiện Cubit"; grep -rnE "extends\s+Cubit|Cubit<" lib test; fail=1; fi
# Cấm print.
if grep -rnE "^\s*print\(" lib >/dev/null; then echo "ERROR  phát hiện print()"; fail=1; fi
exit $fail
