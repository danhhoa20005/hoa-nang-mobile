// Gộp các fragment ARB theo feature thành app_vi.arb / app_en.arb.
//
// NOTE: Mỗi feature sở hữu file `lib/l10n/arb/fragments/<feature>_<locale>.arb`
// để nhiều developer/agent có thể thêm chuỗi song song mà không xung đột
// trên một file ARB chung. Chạy: `dart run tools/merge_arb.dart && flutter gen-l10n`.
import 'dart:convert';
import 'dart:io';

const _locales = ['vi', 'en'];
const _fragmentDir = 'lib/l10n/arb/fragments';
const _outDir = 'lib/l10n/arb';

void main() {
  final dir = Directory(_fragmentDir);
  if (!dir.existsSync()) {
    stderr.writeln('Không tìm thấy $_fragmentDir');
    exitCode = 1;
    return;
  }
  final keySets = <String, Set<String>>{};
  for (final locale in _locales) {
    final merged = <String, Object?>{'@@locale': locale};
    final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('_$locale.arb')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is! Map<String, Object?>) {
        stderr.writeln('ARB không hợp lệ: ${file.path}');
        exitCode = 1;
        return;
      }
      for (final entry in decoded.entries) {
        if (entry.key.startsWith('@@')) continue;
        if (merged.containsKey(entry.key)) {
          stderr.writeln('Trùng khóa "${entry.key}" trong ${file.path}');
          exitCode = 1;
          return;
        }
        merged[entry.key] = entry.value;
      }
    }
    keySets[locale] = merged.keys.where((k) => !k.startsWith('@')).toSet();
    const encoder = JsonEncoder.withIndent('  ');
    File('$_outDir/app_$locale.arb').writeAsStringSync('${encoder.convert(merged)}\n');
    stdout.writeln('app_$locale.arb: ${keySets[locale]!.length} khóa từ ${files.length} fragment');
  }
  final missing = keySets['vi']!.difference(keySets['en']!);
  if (missing.isNotEmpty) {
    stderr.writeln('Thiếu bản dịch en cho: ${missing.join(', ')}');
    exitCode = 1;
  }
}
