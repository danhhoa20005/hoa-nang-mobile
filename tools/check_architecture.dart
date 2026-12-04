// Kiểm định tự động Clean Architecture, Zero-Cubit, BLoC Lint nội bộ,
// chu trình phụ thuộc (Tarjan SCC), bảo mật tĩnh và chống che lỗi.
// Chạy độc lập trong CI & pre-commit: `dart run tools/check_architecture.dart [--root <dir>] [--graph]`.
import 'dart:io';

/// Ngoại lệ duy nhất được duyệt: `SettingsBloc` quản lý `ThemeMode` của Flutter.
const _allowedBlocFlutterImports = <String>{'lib/features/settings/presentation/bloc/settings_bloc.dart'};

/// Ngoại lệ duy nhất được phép gọi `developer.log(` trực tiếp (HN-011).
const _allowedRawDevLogFiles = <String>{'lib/core/logging/redacted_logger.dart'};

const _blocAllowedMethods = <String>{
  'add',
  'addError',
  'close',
  'emit',
  'on',
  'onChange',
  'onError',
  'onEvent',
  'onTransition',
  'state',
  'stream',
  'toString',
};

void main(List<String> args) {
  final printGraph = args.contains('--graph');
  final rootDir = _parseRoot(args);
  final libDir = Directory('$rootDir/lib');
  if (!libDir.existsSync()) {
    stderr.writeln('ERROR: Không tìm thấy thư mục lib/ tại "$rootDir" (hãy chạy từ thư mục mobile/).');
    exitCode = 2;
    return;
  }

  final files = _collectDartFiles(libDir, excludeGen: true);
  final testDir = Directory('$rootDir/test');
  final testFiles = testDir.existsSync() ? _collectDartFiles(testDir, excludeGen: false) : <File>[];

  final violations = <String>[];
  final fileEdges = <String, Set<String>>{};
  final featureEdges = <String, Set<String>>{};

  final importRe = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');
  final cubitRe = RegExp(r'\bextends\s+\w*Cubit\b|\bCubit<');
  final printRe = RegExp(r'(?<![\w.])print\(');
  final debugPrintRe = RegExp(r'(?<![\w.])debugPrint\(');
  final rawDevLogRe = RegExp(r'\bdeveloper\.log\(');
  final ignoreRe = RegExp(r'//\s*ignore(?:_for_file)?:');
  final emptyCatchRe = RegExp(r'\bcatch\s*(?:\([^)]*\))?\s*\{\s*\}');
  final tlsBypassRe = RegExp(r'\bbadCertificateCallback\b');
  final lanIpRe = RegExp(r'''['"]http://(?:192\.168\.|10\.|172\.(?:1[6-9]|2\d|3[01])\.)''');
  final jwtLiteralRe = RegExp(r'''['"]eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}['"]''');
  final conflictRe = RegExp(r'^(?:<{7}\s|>{7}\s)');
  final blocUiCtrlRe = RegExp(
    r'\b(?:BuildContext|TextEditingController|FocusNode|ScrollController|AnimationController)\b',
  );
  final blocFlutterUiRe = RegExp(r'''package:flutter/(?:material|widgets|cupertino)\.dart''');

  for (final file in files) {
    final path = _relPath(rootDir, file.path);
    final content = file.readAsStringSync();
    final lines = content.split('\n');
    final edges = fileEdges.putIfAbsent(path, () => <String>{});
    final srcFeature = _featureOf(path);
    final isBlocFile = path.endsWith('_bloc.dart');

    if (emptyCatchRe.hasMatch(content)) violations.add('EMPTY_CATCH          $path');

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();
      final isComment = trimmed.startsWith('//') || trimmed.startsWith('///') || trimmed.startsWith('*');

      if (conflictRe.hasMatch(line)) violations.add('CONFLICT_MARKER      $path:${i + 1}');
      if (ignoreRe.hasMatch(line)) violations.add('LINT_IGNORE          $path:${i + 1}: $trimmed');
      if (isComment) continue;

      if (cubitRe.hasMatch(line)) violations.add('CUBIT                $path:${i + 1}');
      if (printRe.hasMatch(line)) violations.add('PRINT                $path:${i + 1}');
      if (debugPrintRe.hasMatch(line)) violations.add('DEBUG_PRINT          $path:${i + 1}');
      if (rawDevLogRe.hasMatch(line) && !_allowedRawDevLogFiles.contains(path)) {
        violations.add('RAW_DEV_LOG          $path:${i + 1}');
      }
      if (tlsBypassRe.hasMatch(line)) violations.add('SECURITY_TLS_BYPASS  $path:${i + 1}');
      if (lanIpRe.hasMatch(line)) violations.add('SECURITY_LAN_IP      $path:${i + 1}');
      if (jwtLiteralRe.hasMatch(line)) violations.add('SECURITY_SECRET      $path:${i + 1}');
      if (isBlocFile && blocUiCtrlRe.hasMatch(line)) violations.add('BLOC_UI_CONTROLLER   $path:${i + 1}');

      final m = importRe.firstMatch(line);
      if (m == null) continue;
      final targetRaw = m.group(1)!;

      // 1. Tầng domain phải thuần Dart (không Flutter/Dio/flutter_bloc).
      if (path.contains('/domain/')) {
        if (targetRaw.startsWith('package:flutter/') ||
            targetRaw.startsWith('package:dio/') ||
            targetRaw.startsWith('package:flutter_bloc/')) {
          violations.add('DOMAIN_PKG           $path:${i + 1} -> $targetRaw');
        }
      }

      // 2. BLoC không import thư viện UI Flutter và không import BLoC của feature khác.
      if (isBlocFile) {
        if (blocFlutterUiRe.hasMatch(targetRaw) && !_allowedBlocFlutterImports.contains(path)) {
          violations.add('BLOC_FLUTTER_UI      $path:${i + 1} -> $targetRaw');
        }
        if (targetRaw.endsWith('_bloc.dart') && targetRaw != 'package:flutter_bloc/flutter_bloc.dart') {
          violations.add('BLOC_TO_BLOC         $path:${i + 1} -> $targetRaw');
        }
      }

      if (targetRaw.startsWith('dart:') || targetRaw.startsWith('package:')) {
        if (targetRaw.startsWith('package:school_mobile/')) {
          final resolved = 'lib/${targetRaw.substring('package:school_mobile/'.length)}';
          _recordEdge(path, resolved, srcFeature, edges, featureEdges, violations, i + 1);
        }
        continue;
      }

      final resolved = _resolveRelative(path, targetRaw);
      _recordEdge(path, resolved, srcFeature, edges, featureEdges, violations, i + 1);
    }

    if (isBlocFile) _checkBlocContract(path, lines, violations);
  }

  // 3. Quét conflict marker và skip test trong test/.
  final skipRe = RegExp(r'''\bskip\s*:\s*(?:true|['"])''');
  for (final file in testFiles) {
    final path = _relPath(rootDir, file.path);
    final lines = file.readAsStringSync().split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (conflictRe.hasMatch(line)) violations.add('CONFLICT_MARKER      $path:${i + 1}');
      final trimmed = line.trim();
      if (!trimmed.startsWith('//') && skipRe.hasMatch(line)) {
        violations.add('SKIPPED_TEST         $path:${i + 1}: $trimmed');
      }
    }
  }

  // 4. Chu trình file-level và feature-level (Tarjan SCC).
  for (final cycle in _findCycles(fileEdges)) {
    violations.add('FILE_CYCLE           ${cycle.join(' -> ')} -> ${cycle.first}');
  }
  for (final cycle in _findCycles(featureEdges)) {
    violations.add('FEAT_CYCLE           ${cycle.join(' -> ')} -> ${cycle.first}');
  }

  if (printGraph || violations.isEmpty) {
    stdout.writeln('=== FEATURE DEPENDENCY GRAPH (${featureEdges.length} features) ===');
    final keys = featureEdges.keys.toList()..sort();
    for (final k in keys) {
      final deps = featureEdges[k]!.toList()..sort();
      stdout.writeln('  $k -> ${deps.isEmpty ? '(independent)' : deps.join(', ')}');
    }
    stdout.writeln('Scanned ${files.length} lib files and ${testFiles.length} test files.');
  }

  if (violations.isNotEmpty) {
    stderr.writeln('=== ARCHITECTURE & SECURITY VIOLATIONS (${violations.length}) ===');
    for (final v in violations) {
      stderr.writeln('  $v');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln('OK: 0 architecture/BLoC/security violations, 0 file cycles, 0 feature cycles.');
}

/// Kiểm tra hợp đồng bloc_lint nội bộ cho tệp `*_bloc.dart`:
/// tên file khớp tên class, không public field, không public method ngoài API Bloc.
void _checkBlocContract(String path, List<String> lines, List<String> violations) {
  final fileName = path.split('/').last;
  final classRe = RegExp(r'^\s*(?:final\s+|base\s+)?class\s+(\w+Bloc)\s+extends\s+\w*Bloc<');
  final fieldRe = RegExp(r'^\s+(?:final\s+|late\s+|var\s+)?(?:[A-Z]\w*(?:<[^>]*>)?\??\s+)([a-z]\w*)\s*[=;]');
  final methodRe = RegExp(r'^\s+(?:[A-Za-z_][\w<>?,\s]*\s+)?(?:get\s+|set\s+)?([a-z]\w*)\s*\(');

  const nonMethodKeywords = <String>{'super', 'assert', 'if', 'for', 'while', 'switch', 'return', 'catch', 'on'};
  var inBloc = false;
  var inCtorHeader = false;
  var braceDepth = 0;
  var prevOverride = false;
  String? blocName;

  for (var i = 0; i < lines.length; i++) {
    final raw = lines[i];
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('//') || trimmed.startsWith('///')) continue;

    if (!inBloc) {
      final cm = classRe.firstMatch(raw);
      if (cm != null) {
        final matchedName = cm.group(1)!;
        blocName = matchedName;
        final expectedFile = '${_toSnakeCase(matchedName)}.dart';
        if (fileName != expectedFile) {
          violations.add('BLOC_FILE_NAMING     $path:${i + 1} ($matchedName -> expected $expectedFile)');
        }
        inBloc = true;
        inCtorHeader = false;
        braceDepth = _braceDelta(raw);
        prevOverride = false;
      }
      continue;
    }

    if (inCtorHeader) {
      final delta = _braceDelta(raw);
      braceDepth += delta;
      if (trimmed.endsWith(';') || delta > 0) inCtorHeader = false;
      continue;
    }

    if (braceDepth == 1) {
      if (trimmed == '@override') {
        prevOverride = true;
        continue;
      }
      if (trimmed.startsWith('$blocName(') || trimmed.startsWith('factory $blocName')) {
        final delta = _braceDelta(raw);
        braceDepth += delta;
        if (!trimmed.endsWith(';') && delta == 0) inCtorHeader = true;
        prevOverride = false;
        continue;
      }
      if (!trimmed.startsWith('static ') && !trimmed.startsWith('@') && !trimmed.startsWith(':')) {
        final mm = methodRe.firstMatch(raw);
        if (mm != null) {
          final name = mm.group(1)!;
          final isPublic = !name.startsWith('_');
          if (isPublic &&
              !prevOverride &&
              !nonMethodKeywords.contains(name) &&
              !_blocAllowedMethods.contains(name) &&
              name != blocName) {
            violations.add('BLOC_PUBLIC_METHOD   $path:${i + 1} ($blocName.$name)');
          }
        } else {
          final fm = fieldRe.firstMatch(raw);
          if (fm != null) {
            final name = fm.group(1)!;
            if (!name.startsWith('_') && !prevOverride) {
              violations.add('BLOC_PUBLIC_FIELD    $path:${i + 1} ($blocName.$name)');
            }
          }
        }
      }
      prevOverride = false;
    }

    braceDepth += _braceDelta(raw);
    if (braceDepth <= 0) {
      inBloc = false;
      inCtorHeader = false;
      blocName = null;
      braceDepth = 0;
    }
  }
}

int _braceDelta(String line) {
  var delta = 0;
  var inSingle = false;
  var inDouble = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == r'\' && (inSingle || inDouble)) {
      i++;
      continue;
    }
    if (!inDouble && ch == "'") {
      inSingle = !inSingle;
    } else if (!inSingle && ch == '"') {
      inDouble = !inDouble;
    } else if (!inSingle && !inDouble) {
      if (ch == '{') delta++;
      if (ch == '}') delta--;
    }
  }
  return delta;
}

String _toSnakeCase(String input) {
  final buf = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    final isUpper = ch.codeUnitAt(0) >= 65 && ch.codeUnitAt(0) <= 90;
    if (isUpper && i > 0) buf.write('_');
    buf.write(ch.toLowerCase());
  }
  return buf.toString();
}

void _recordEdge(
  String src,
  String dst,
  String? srcFeature,
  Set<String> edges,
  Map<String, Set<String>> featureEdges,
  List<String> violations,
  int line,
) {
  edges.add(dst);

  if (src.startsWith('lib/core/') && (dst.startsWith('lib/app/') || dst.startsWith('lib/features/'))) {
    violations.add('CORE_UPWARD          $src:$line -> $dst');
  }
  if (src.contains('/domain/') &&
      (dst.contains('/data/') || dst.contains('/presentation/') || dst.startsWith('lib/app/'))) {
    violations.add('DOMAIN_LAYER         $src:$line -> $dst');
  }
  if (src.contains('/data/') && dst.contains('/presentation/')) {
    violations.add('DATA_TO_UI           $src:$line -> $dst');
  }
  if (src.contains('/presentation/') && (dst.contains('/data/') || dst == 'lib/core/network/api_client.dart')) {
    violations.add('UI_TO_DATA           $src:$line -> $dst');
  }

  if (srcFeature != null) {
    final dstFeature = _featureOf(dst);
    featureEdges.putIfAbsent(srcFeature, () => <String>{});
    if (dstFeature != null && dstFeature != srcFeature) {
      featureEdges[srcFeature]!.add(dstFeature);
    }
  }
}

String _parseRoot(List<String> args) {
  final idx = args.indexOf('--root');
  if (idx != -1 && idx + 1 < args.length) return args[idx + 1];
  return '.';
}

List<File> _collectDartFiles(Directory dir, {required bool excludeGen}) {
  return dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !excludeGen || !f.path.replaceAll(r'\', '/').contains('lib/l10n/gen/'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

String _relPath(String rootDir, String fullPath) {
  final normRoot = rootDir.replaceAll(r'\', '/').replaceFirst(RegExp(r'/$'), '');
  final normFull = fullPath.replaceAll(r'\', '/');
  if (normRoot == '.') return normFull.replaceFirst(RegExp(r'^\./'), '');
  if (normFull.startsWith('$normRoot/')) return normFull.substring(normRoot.length + 1);
  return normFull;
}

String? _featureOf(String path) {
  const prefix = 'lib/features/';
  if (!path.startsWith(prefix)) return null;
  final rest = path.substring(prefix.length);
  final slash = rest.indexOf('/');
  return slash == -1 ? null : rest.substring(0, slash);
}

String _resolveRelative(String fromPath, String rel) {
  final parts = fromPath.split('/')..removeLast();
  for (final seg in rel.split('/')) {
    if (seg.isEmpty || seg == '.') continue;
    if (seg == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(seg);
    }
  }
  return parts.join('/');
}

List<List<String>> _findCycles(Map<String, Set<String>> graph) {
  var index = 0;
  final indices = <String, int>{};
  final lowlink = <String, int>{};
  final stack = <String>[];
  final onStack = <String>{};
  final cycles = <List<String>>[];

  void strongConnect(String v) {
    indices[v] = index;
    lowlink[v] = index;
    index++;
    stack.add(v);
    onStack.add(v);

    for (final w in graph[v] ?? const <String>{}) {
      if (!indices.containsKey(w)) {
        strongConnect(w);
        if (lowlink[w]! < lowlink[v]!) lowlink[v] = lowlink[w]!;
      } else if (onStack.contains(w)) {
        if (indices[w]! < lowlink[v]!) lowlink[v] = indices[w]!;
      }
    }

    if (lowlink[v] == indices[v]) {
      final scc = <String>[];
      while (true) {
        final w = stack.removeLast();
        onStack.remove(w);
        scc.add(w);
        if (w == v) break;
      }
      if (scc.length > 1) cycles.add(scc.reversed.toList());
    }
  }

  for (final v in graph.keys) {
    if (!indices.containsKey(v)) strongConnect(v);
  }
  return cycles;
}
