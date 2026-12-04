// Cổng đo chất lượng cấu trúc (chống Callback Hell, God Class, import sâu) kèm Baseline Ratchet.
//
// NOTE (CODE-01): Độ dài file (>250 / >350 dòng) và độ dài hàm logic (>40 dòng) chỉ là tín hiệu
// advisory cho code review — KHÔNG chặn build hay ép tách file/hàm máy móc. Các luật cấu trúc thật
// (nesting > 4, positional params > 3, BLoC > 12 handler, non-widget class > 18 method, import > 4 cấp)
// vẫn được kiểm soát chặt bằng baseline ratchet.
//
// Sử dụng:
//   dart run tools/check_quality_metrics.dart [--root <dir>] [--baseline <path>] [--seed]
import 'dart:convert';
import 'dart:io';

const int _fileWarnLines = 250;
const int _fileAdvisoryLines = 350;
const int _logicFnAdvisoryLines = 40;
const int _logicNestingLimit = 4;
const int _maxPositionalParams = 3;
const int _maxBlocHandlers = 12;
const int _maxClassMethods = 18;
const int _maxRelativeParentClimbs = 4;

void main(List<String> args) {
  final rootDir = _argValue(args, '--root') ?? '.';
  final baselinePath = _argValue(args, '--baseline') ?? '$rootDir/tools/quality_baseline.json';
  final seedMode = args.contains('--seed');
  final libDir = Directory('$rootDir/lib');
  if (!libDir.existsSync()) {
    stderr.writeln('ERROR: Không tìm thấy thư mục lib/ tại "$rootDir".');
    exitCode = 2;
    return;
  }

  final files = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).where((f) {
    final p = f.path.replaceAll(r'\', '/');
    return !p.contains('lib/l10n/gen/') && !p.endsWith('.g.dart') && !p.endsWith('.freezed.dart');
  }).toList()..sort((a, b) => a.path.compareTo(b.path));

  final fileAdvisoriesOver250 = <String>[];
  final fileAdvisoriesOver350 = <String>[];
  final functionLengthAdvisories = <String, int>{};
  final findings = <String, int>{};

  for (final file in files) {
    final path = _relPath(rootDir, file.path);
    final raw = file.readAsStringSync();
    final rawLines = raw.split('\n');
    final totalLines = rawLines.length;

    if (totalLines > _fileAdvisoryLines) {
      fileAdvisoriesOver350.add('ADVISORY file-length::$path = $totalLines (review signal > $_fileAdvisoryLines)');
    } else if (totalLines > _fileWarnLines) {
      fileAdvisoriesOver250.add('ADVISORY file-length::$path = $totalLines (review signal > $_fileWarnLines)');
    }

    final masked = _maskDart(raw);
    final maskedLines = masked.split('\n');
    final isLogicFile = _isLogicPath(path);

    _checkDeepImports(path, rawLines, findings);
    _checkBlocHandlers(path, masked, findings);
    _checkFunctionsAndClasses(
      path,
      maskedLines,
      isLogicFile: isLogicFile,
      findings: findings,
      fnLengthAdvisories: functionLengthAdvisories,
    );
  }

  if (seedMode) {
    final sortedKeys = findings.keys.toList()..sort();
    final payload = <String, Object>{
      'version': 2,
      'advisoryThresholds': {
        'fileWarnLines': _fileWarnLines,
        'fileReviewLines': _fileAdvisoryLines,
        'logicFunctionReviewLines': _logicFnAdvisoryLines,
      },
      'limits': {
        'logicNestingDepth': _logicNestingLimit,
        'maxPositionalParams': _maxPositionalParams,
        'maxBlocHandlers': _maxBlocHandlers,
        'maxClassMethods': _maxClassMethods,
        'maxRelativeParentClimbs': _maxRelativeParentClimbs,
      },
      'entries': {for (final k in sortedKeys) k: findings[k]!},
    };
    final outFile = File(baselinePath);
    outFile.parent.createSync(recursive: true);
    outFile.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(payload)}\n');
    stdout.writeln('Seeded ${sortedKeys.length} structural baseline entries to $baselinePath.');
    return;
  }

  final baseline = _loadBaseline(baselinePath);
  final errors = <String>[];
  var heldCount = 0;
  final improved = <String>[];

  for (final entry in findings.entries) {
    final ceiling = baseline[entry.key];
    if (ceiling == null) {
      errors.add('NEW      ${entry.key} = ${entry.value}');
    } else if (entry.value > ceiling) {
      errors.add('GREW     ${entry.key} = ${entry.value} (baseline ceiling $ceiling)');
    } else {
      heldCount++;
      if (entry.value < ceiling) {
        improved.add('IMPROVED ${entry.key}: $ceiling -> ${entry.value}');
      }
    }
  }
  for (final key in baseline.keys) {
    if (!findings.containsKey(key)) {
      improved.add('RESOLVED $key (baseline was ${baseline[key]})');
    }
  }

  stdout.writeln(
    'Quality metrics scanned ${files.length} files: '
    'advisory(${fileAdvisoriesOver350.length} files >350, ${fileAdvisoriesOver250.length} files 251-350, '
    '${functionLengthAdvisories.length} logic fns >$_logicFnAdvisoryLines), '
    '$heldCount baseline-held, ${improved.length} improved.',
  );
  if (improved.isNotEmpty) {
    stdout.writeln('Tip: ${improved.length} legacy items improved — run --seed in a standalone commit to tighten.');
  }

  if (errors.isNotEmpty) {
    stderr.writeln('=== QUALITY METRIC VIOLATIONS (${errors.length}) ===');
    for (final e in errors) {
      stderr.writeln('  $e');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln('OK: 0 new/regressed structural quality metric violations (LOC is advisory-only, ratchet held).');
}

bool _isLogicPath(String path) {
  return path.contains('/domain/') ||
      path.contains('/data/') ||
      path.contains('/bloc/') ||
      path.startsWith('lib/core/network/') ||
      path.startsWith('lib/core/errors/') ||
      path.startsWith('lib/core/result/') ||
      path.startsWith('lib/core/utils/');
}

void _checkDeepImports(String path, List<String> lines, Map<String, int> findings) {
  final importRe = RegExp(r'''^\s*(?:import|export)\s+['"]((?:\.\./)+)''');
  var maxDepth = 0;
  for (final line in lines) {
    final m = importRe.firstMatch(line);
    if (m == null) continue;
    final depth = RegExp(r'\.\./').allMatches(m.group(1)!).length;
    if (depth > maxDepth) maxDepth = depth;
  }
  if (maxDepth > _maxRelativeParentClimbs) {
    findings['deep-relative-import::$path'] = maxDepth;
  }
}

void _checkBlocHandlers(String path, String masked, Map<String, int> findings) {
  if (!path.endsWith('_bloc.dart')) return;
  final count = RegExp(r'\bon<[^>]+>\s*\(').allMatches(masked).length;
  if (count > _maxBlocHandlers) {
    findings['bloc-handler-count::$path'] = count;
  }
}

void _checkFunctionsAndClasses(
  String path,
  List<String> lines, {
  required bool isLogicFile,
  required Map<String, int> findings,
  required Map<String, int> fnLengthAdvisories,
}) {
  final classRe = RegExp(r'^\s*(?:abstract\s+|final\s+|sealed\s+|base\s+|mixin\s+)?(?:class|mixin)\s+(\w+)([^\{]*)\{');
  final fnHeaderRe = RegExp(
    r'^\s*(?:(?:static|external|abstract|Future<[^>]*>|FutureOr<[^>]*>|Stream<[^>]*>|[\w<>?.\[\]]+)\s+)*(_?[a-z]\w*)\s*(?:<[^>]*>)?\s*\(',
  );
  const controlKeywords = <String>{'if', 'for', 'while', 'switch', 'catch', 'return', 'assert', 'super', 'this'};
  final nonDeclPrefixRe = RegExp(r'^\s*(?:const|new|return|throw|await|final|var|yield)\b');

  String? activeClass;
  var activeClassIsWidget = false;
  var classBraceDepth = 0;
  var methodCount = 0;

  var braceDepth = 0;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final trimmed = line.trim();

    if (activeClass == null && braceDepth == 0) {
      final cm = classRe.firstMatch(line);
      if (cm != null) {
        activeClass = cm.group(1);
        final clause = cm.group(2) ?? '';
        activeClassIsWidget = RegExp(
          r'\b(?:StatelessWidget|StatefulWidget|State<|CustomPainter|SingleChildRenderObjectWidget)\b',
        ).hasMatch(clause);
        classBraceDepth = braceDepth + _countDelta(line);
        methodCount = 0;
        braceDepth = classBraceDepth;
        continue;
      }
    }

    final isMemberLevel = (activeClass == null && braceDepth == 0) || (activeClass != null && braceDepth == 1);
    if (isMemberLevel && trimmed.isNotEmpty && !nonDeclPrefixRe.hasMatch(line)) {
      final fm = fnHeaderRe.firstMatch(line);
      if (fm != null) {
        final fnName = fm.group(1)!;
        final isConstructor = activeClass != null && fnName == activeClass;
        if (!controlKeywords.contains(fnName) && !isConstructor && !trimmed.endsWith(';')) {
          final sig = _collectSignature(lines, i);
          if (sig != null) {
            if (activeClass != null && !activeClassIsWidget) methodCount++;

            // Đếm tham số vị trí (bỏ qua @override bắt buộc theo SDK như buildTransitions).
            final isOverride = i > 0 && lines[i - 1].trim() == '@override';
            final positional = _countPositionalParams(sig.params);
            if (!isOverride && positional > _maxPositionalParams && fnName != 'build' && fnName != 'copyWith') {
              _recordMax(findings, 'positional-params::$path::$fnName', positional);
            }

            if (sig.hasBlockBody && isLogicFile && fnName != 'build') {
              final bodyStats = _measureBlock(lines, sig.openBraceLine);
              if (bodyStats.effectiveLines > _logicFnAdvisoryLines) {
                _recordMax(fnLengthAdvisories, 'logic-function-length::$path::$fnName', bodyStats.effectiveLines);
              }
              if (bodyStats.maxNesting > _logicNestingLimit) {
                _recordMax(findings, 'logic-nesting-depth::$path::$fnName', bodyStats.maxNesting);
              }
            }
          }
        }
      }
    }

    braceDepth += _countDelta(line);
    if (activeClass != null && braceDepth <= 0) {
      if (!activeClassIsWidget && methodCount > _maxClassMethods) {
        _recordMax(findings, 'god-class-methods::$path::$activeClass', methodCount);
      }
      activeClass = null;
      activeClassIsWidget = false;
      methodCount = 0;
      braceDepth = 0;
    }
  }
}

({String params, bool hasBlockBody, int openBraceLine})? _collectSignature(List<String> lines, int startLine) {
  final buf = StringBuffer();
  var parenDepth = 0;
  var seenOpenParen = false;
  var paramsStart = -1;
  var paramsEnd = -1;
  var offset = 0;

  for (var i = startLine; i < lines.length && i < startLine + 12; i++) {
    final line = lines[i];
    for (var j = 0; j < line.length; j++) {
      final ch = line[j];
      buf.write(ch);
      if (ch == '(') {
        if (!seenOpenParen) {
          seenOpenParen = true;
          paramsStart = offset + 1;
        }
        parenDepth++;
      } else if (ch == ')') {
        parenDepth--;
        if (seenOpenParen && parenDepth == 0) {
          paramsEnd = offset;
        }
      } else if (seenOpenParen && parenDepth == 0) {
        if (ch == '{') {
          final text = buf.toString();
          return (params: text.substring(paramsStart, paramsEnd), hasBlockBody: true, openBraceLine: i);
        }
        if (ch == ';' || (ch == '=' && j + 1 < line.length && line[j + 1] == '>')) {
          final text = buf.toString();
          return (params: text.substring(paramsStart, paramsEnd), hasBlockBody: false, openBraceLine: i);
        }
      }
      offset++;
    }
    buf.write('\n');
    offset++;
  }
  return null;
}

int _countPositionalParams(String rawParams) {
  final trimmed = rawParams.trim();
  if (trimmed.isEmpty) return 0;
  var count = 0;
  var depth = 0;
  var inNamed = false;
  var hasToken = false;

  for (var i = 0; i < trimmed.length; i++) {
    final ch = trimmed[i];
    if (ch == '{' && depth == 0) {
      if (hasToken) count++;
      inNamed = true;
      break;
    }
    if (ch == '<' || ch == '(' || ch == '[') {
      depth++;
    } else if (ch == '>' || ch == ')' || ch == ']') {
      if (depth > 0) depth--;
    } else if (ch == ',' && depth == 0) {
      if (hasToken) count++;
      hasToken = false;
      continue;
    }
    if (ch.trim().isNotEmpty) hasToken = true;
  }
  if (!inNamed && hasToken) count++;
  return count;
}

({int effectiveLines, int maxNesting}) _measureBlock(List<String> lines, int openBraceLine) {
  var depth = 0;
  var maxDepth = 0;
  var effective = 0;
  var started = false;

  for (var i = openBraceLine; i < lines.length; i++) {
    final line = lines[i];
    final trimmed = line.trim();
    if (started && trimmed.isNotEmpty) effective++;
    for (var j = 0; j < line.length; j++) {
      final ch = line[j];
      if (ch == '{') {
        depth++;
        started = true;
        if (depth - 1 > maxDepth) maxDepth = depth - 1;
      } else if (ch == '}') {
        depth--;
        if (started && depth == 0) {
          return (effectiveLines: effective, maxNesting: maxDepth);
        }
      }
    }
  }
  return (effectiveLines: effective, maxNesting: maxDepth);
}

int _countDelta(String line) {
  var d = 0;
  for (var i = 0; i < line.length; i++) {
    if (line[i] == '{') d++;
    if (line[i] == '}') d--;
  }
  return d;
}

/// Che toàn bộ chuỗi và comment bằng khoảng trắng (giữ nguyên số dòng) để đếm ngoặc/hàm chính xác.
String _maskDart(String src) {
  final out = StringBuffer();
  final n = src.length;
  var i = 0;
  while (i < n) {
    final ch = src[i];
    final next = i + 1 < n ? src[i + 1] : '';
    if (ch == '/' && next == '/') {
      while (i < n && src[i] != '\n') {
        out.write(' ');
        i++;
      }
      continue;
    }
    if (ch == '/' && next == '*') {
      out.write('  ');
      i += 2;
      while (i < n) {
        if (src[i] == '*' && i + 1 < n && src[i + 1] == '/') {
          out.write('  ');
          i += 2;
          break;
        }
        out.write(src[i] == '\n' ? '\n' : ' ');
        i++;
      }
      continue;
    }
    final isRaw = ch == 'r' && (next == "'" || next == '"');
    if (isRaw || ch == "'" || ch == '"') {
      final q = isRaw ? next : ch;
      if (isRaw) {
        out.write(' ');
        i++;
      }
      final triple = i + 2 < n && src[i + 1] == q && src[i + 2] == q;
      final delimLen = triple ? 3 : 1;
      out.write(' ' * delimLen);
      i += delimLen;
      while (i < n) {
        if (!isRaw && src[i] == r'\') {
          out.write('  ');
          i += 2;
          continue;
        }
        if (triple && i + 2 < n && src[i] == q && src[i + 1] == q && src[i + 2] == q) {
          out.write('   ');
          i += 3;
          break;
        }
        if (!triple && src[i] == q) {
          out.write(' ');
          i++;
          break;
        }
        out.write(src[i] == '\n' ? '\n' : ' ');
        i++;
      }
      continue;
    }
    out.write(ch);
    i++;
  }
  return out.toString();
}

void _recordMax(Map<String, int> map, String key, int val) {
  final prev = map[key];
  if (prev == null || val > prev) map[key] = val;
}

Map<String, int> _loadBaseline(String path) {
  final f = File(path);
  if (!f.existsSync()) return const <String, int>{};
  final raw = jsonDecode(f.readAsStringSync());
  if (raw is! Map<String, dynamic>) return const <String, int>{};
  final entries = raw['entries'];
  if (entries is! Map<String, dynamic>) return const <String, int>{};
  return {for (final e in entries.entries) e.key: (e.value as num).toInt()};
}

String? _argValue(List<String> args, String flag) {
  final idx = args.indexOf(flag);
  if (idx != -1 && idx + 1 < args.length) return args[idx + 1];
  return null;
}

String _relPath(String rootDir, String fullPath) {
  final normRoot = rootDir.replaceAll(r'\', '/').replaceFirst(RegExp(r'/$'), '');
  final normFull = fullPath.replaceAll(r'\', '/');
  if (normRoot == '.') return normFull.replaceFirst(RegExp(r'^\./'), '');
  if (normFull.startsWith('$normRoot/')) return normFull.substring(normRoot.length + 1);
  return normFull;
}
