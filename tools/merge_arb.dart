// Gộp các fragment ARB theo feature thành app_vi.arb / app_en.arb và sinh pure_l10n.dart cho tầng thuần Dart.
//
// NOTE:
// - Fragment UI (`lib/l10n/arb/fragments/<feature>_<locale>.arb`) được gộp vào `app_vi.arb` / `app_en.arb`
//   để `flutter gen-l10n` sinh `AppLocalizations`.
// - Fragment thuần Dart (`lib/l10n/arb/fragments/pure_<feature>_<locale>.arb`) được sinh thành
//   `lib/l10n/gen/pure_l10n.dart` (không import Flutter) cho domain, data, BLoC, enum.
// Chạy: `dart run tools/merge_arb.dart && flutter gen-l10n`.
import 'dart:convert';
import 'dart:io';

const _locales = ['vi', 'en'];
const _fragmentDir = 'lib/l10n/arb/fragments';
const _outDir = 'lib/l10n/arb';
const _pureOutPath = 'lib/l10n/gen/pure_l10n.dart';
final _placeholderRe = RegExp(r'\{([a-zA-Z][a-zA-Z0-9_]*)\}');

void main() {
  final dir = Directory(_fragmentDir);
  if (!dir.existsSync()) {
    stderr.writeln('Không tìm thấy $_fragmentDir');
    exitCode = 1;
    return;
  }

  final uiMaps = _mergeGroup(dir, pure: false);
  if (uiMaps == null) return;
  for (final locale in _locales) {
    const encoder = JsonEncoder.withIndent('  ');
    File('$_outDir/app_$locale.arb').writeAsStringSync('${encoder.convert(uiMaps[locale])}\n');
    final keyCount = uiMaps[locale]!.keys.where((k) => !k.startsWith('@')).length;
    stdout.writeln('app_$locale.arb: $keyCount khóa');
  }
  if (!_verifyParity('UI ARB', uiMaps['vi']!, uiMaps['en']!)) return;

  final pureMaps = _mergeGroup(dir, pure: true);
  if (pureMaps == null) return;
  if (!_verifyParity('Pure ARB', pureMaps['vi']!, pureMaps['en']!)) return;
  _generatePureL10n(pureMaps['vi']!, pureMaps['en']!);
}

Map<String, Map<String, Object?>>? _mergeGroup(Directory dir, {required bool pure}) {
  final result = <String, Map<String, Object?>>{};
  for (final locale in _locales) {
    final merged = <String, Object?>{'@@locale': locale};
    final files = dir.listSync().whereType<File>().where((f) {
      final name = f.uri.pathSegments.last;
      final isPure = name.startsWith('pure_');
      return isPure == pure && name.endsWith('_$locale.arb');
    }).toList()..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is! Map<String, Object?>) {
        stderr.writeln('ARB không hợp lệ: ${file.path}');
        exitCode = 1;
        return null;
      }
      for (final entry in decoded.entries) {
        if (entry.key.startsWith('@@')) continue;
        if (merged.containsKey(entry.key)) {
          stderr.writeln('Trùng khóa "${entry.key}" trong ${file.path}');
          exitCode = 1;
          return null;
        }
        merged[entry.key] = entry.value;
      }
    }
    result[locale] = merged;
  }
  return result;
}

bool _verifyParity(String label, Map<String, Object?> vi, Map<String, Object?> en) {
  final viKeys = vi.keys.where((k) => !k.startsWith('@')).toSet();
  final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
  final missingEn = viKeys.difference(enKeys);
  final extraEn = enKeys.difference(viKeys);
  if (missingEn.isNotEmpty) {
    stderr.writeln('[$label] Thiếu bản dịch en cho: ${missingEn.join(', ')}');
    exitCode = 1;
    return false;
  }
  if (extraEn.isNotEmpty) {
    stderr.writeln('[$label] Dư khóa en không có trong vi: ${extraEn.join(', ')}');
    exitCode = 1;
    return false;
  }
  for (final key in viKeys) {
    final viVal = vi[key];
    final enVal = en[key];
    if (viVal is! String || enVal is! String) continue;
    final viPh = _extractPlaceholders(viVal);
    final enPh = _extractPlaceholders(enVal);
    if (viPh.length != enPh.length || !viPh.containsAll(enPh)) {
      stderr.writeln('[$label] Lệch placeholder tại "$key": vi=$viPh vs en=$enPh');
      exitCode = 1;
      return false;
    }
  }
  return true;
}

Set<String> _extractPlaceholders(String template) =>
    _placeholderRe.allMatches(template).map((m) => m.group(1)!).toSet();

void _generatePureL10n(Map<String, Object?> vi, Map<String, Object?> en) {
  final keys = vi.keys.where((k) => !k.startsWith('@')).toList()..sort();
  final buf = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln('// Sinh tự động bởi `dart run tools/merge_arb.dart` từ `lib/l10n/arb/fragments/pure_*_{vi,en}.arb`.')
    ..writeln('// ignore_for_file: type=lint')
    ..writeln("import '../../core/localization/app_locale.dart';")
    ..writeln()
    ..writeln('/// Chuỗi bản địa hóa thuần Dart (không phụ thuộc Flutter) cho tầng domain, data, BLoC và enum.')
    ..writeln('abstract final class PureL10n {')
    ..writeln(
      "  static bool _isEn(String? locale) => (locale ?? AppLocale.languageCode).toLowerCase().startsWith('en');",
    )
    ..writeln();

  for (final key in keys) {
    final viTemplate = vi[key]! as String;
    final enTemplate = en[key]! as String;
    final meta = vi['@$key'];
    final placeholders = _orderedPlaceholders(viTemplate, meta);
    final viExpr = _toDartString(viTemplate, placeholders.keys.toSet());
    final enExpr = _toDartString(enTemplate, placeholders.keys.toSet());
    if (placeholders.isEmpty) {
      buf.writeln('  static String $key([String? locale]) => _isEn(locale) ? $enExpr : $viExpr;');
    } else {
      final params = placeholders.entries.map((e) => '${e.value} ${e.key}').join(', ');
      buf.writeln('  static String $key($params, [String? locale]) => _isEn(locale) ? $enExpr : $viExpr;');
    }
  }
  buf.writeln('}');

  final outFile = File(_pureOutPath);
  outFile.parent.createSync(recursive: true);
  outFile.writeAsStringSync(buf.toString());

  final fmt = Process.runSync(Platform.resolvedExecutable, ['format', '-l', '120', _pureOutPath]);
  if (fmt.exitCode != 0) {
    stderr.writeln('Lỗi format $_pureOutPath: ${fmt.stderr}');
    exitCode = 1;
    return;
  }
  stdout.writeln('$_pureOutPath: ${keys.length} khóa thuần Dart');
}

Map<String, String> _orderedPlaceholders(String template, Object? meta) {
  final result = <String, String>{};
  final metaPlaceholders = meta is Map<String, Object?> ? meta['placeholders'] : null;
  if (metaPlaceholders is Map<String, Object?>) {
    for (final entry in metaPlaceholders.entries) {
      final cfg = entry.value;
      final type = cfg is Map<String, Object?> && cfg['type'] is String ? cfg['type']! as String : 'Object';
      result[entry.key] = type;
    }
  }
  for (final m in _placeholderRe.allMatches(template)) {
    result.putIfAbsent(m.group(1)!, () => 'Object');
  }
  return result;
}

String _toDartString(String template, Set<String> placeholders) {
  final out = StringBuffer("'");
  var cursor = 0;
  for (final m in _placeholderRe.allMatches(template)) {
    final name = m.group(1)!;
    if (!placeholders.contains(name)) continue;
    out.write(_escapeDartLiteral(template.substring(cursor, m.start)));
    out.write('\${$name}');
    cursor = m.end;
  }
  out.write(_escapeDartLiteral(template.substring(cursor)));
  out.write("'");
  return out.toString();
}

String _escapeDartLiteral(String raw) => raw
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll(r'$', r'\$')
    .replaceAll('\n', r'\n')
    .replaceAll('\r', r'\r');
