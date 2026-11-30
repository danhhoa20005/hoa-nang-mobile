// Kiểm định kiến trúc Clean Architecture, import layer, chu trình phụ thuộc và
// quy tắc mã nguồn chạy được độc lập trong CI (`dart run tools/check_architecture.dart`).
import 'dart:io';

void main(List<String> args) {
  final printGraph = args.contains('--graph');
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln('ERROR: Không tìm thấy thư mục lib/ (hãy chạy từ thư mục mobile/).');
    exitCode = 2;
    return;
  }

  final files =
      libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.contains('lib/l10n/gen/'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final violations = <String>[];
  final fileEdges = <String, Set<String>>{};
  final featureEdges = <String, Set<String>>{};

  final importRe = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');
  final cubitRe = RegExp(r'\bextends\s+Cubit\b|\bCubit<');
  final printRe = RegExp(r'^\s*print\(');
  final ignoreRe = RegExp(r'//\s*ignore(?:_for_file)?:');
  final emptyCatchRe = RegExp(r'\bcatch\s*(?:\([^)]*\))?\s*\{\s*\}');

  for (final file in files) {
    final path = _norm(file.path);
    final content = file.readAsStringSync();
    final lines = content.split('\n');
    final edges = fileEdges.putIfAbsent(path, () => <String>{});
    final srcFeature = _featureOf(path);

    if (emptyCatchRe.hasMatch(content)) {
      violations.add('EMPTY_CATCH  $path');
    }

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (cubitRe.hasMatch(line)) violations.add('CUBIT        $path:${i + 1}');
      if (printRe.hasMatch(line)) violations.add('PRINT        $path:${i + 1}');
      if (ignoreRe.hasMatch(line)) violations.add('LINT_IGNORE  $path:${i + 1}: ${line.trim()}');

      final m = importRe.firstMatch(line);
      if (m == null) continue;
      final targetRaw = m.group(1)!;

      // 1. Kiểm tra tầng domain thuần Dart (không Flutter/Dio/data/presentation).
      if (path.contains('/domain/')) {
        if (targetRaw.startsWith('package:flutter/') ||
            targetRaw.startsWith('package:dio/') ||
            targetRaw.startsWith('package:flutter_bloc/')) {
          violations.add('DOMAIN_PKG   $path:${i + 1} -> $targetRaw');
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
  }

  // 3. Kiểm tra chu trình file-level (Tarjan SCC).
  final fileCycles = _findCycles(fileEdges);
  for (final cycle in fileCycles) {
    violations.add('FILE_CYCLE   ${cycle.join(' -> ')} -> ${cycle.first}');
  }

  // 4. Kiểm tra chu trình feature-level (Tarjan SCC).
  final featureCycles = _findCycles(featureEdges);
  for (final cycle in featureCycles) {
    violations.add('FEAT_CYCLE   ${cycle.join(' -> ')} -> ${cycle.first}');
  }

  if (printGraph || violations.isEmpty) {
    stdout.writeln('=== FEATURE DEPENDENCY GRAPH (${featureEdges.length} features) ===');
    final keys = featureEdges.keys.toList()..sort();
    for (final k in keys) {
      final deps = featureEdges[k]!.toList()..sort();
      stdout.writeln('  $k -> ${deps.isEmpty ? '(independent)' : deps.join(', ')}');
    }
    stdout.writeln('Scanned ${files.length} handwritten Dart files.');
  }

  if (violations.isNotEmpty) {
    stderr.writeln('=== ARCHITECTURE VIOLATIONS (${violations.length}) ===');
    for (final v in violations) {
      stderr.writeln('  $v');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln('OK: 0 architecture violations, 0 file cycles, 0 feature cycles.');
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

  // Tầng core không được phụ thuộc ngược lên app/ hoặc features/.
  if (src.startsWith('lib/core/') && (dst.startsWith('lib/app/') || dst.startsWith('lib/features/'))) {
    violations.add('CORE_UPWARD  $src:$line -> $dst');
  }

  // Tầng domain không được import data/ hoặc presentation/ hoặc app/.
  if (src.contains('/domain/') &&
      (dst.contains('/data/') || dst.contains('/presentation/') || dst.startsWith('lib/app/'))) {
    violations.add('DOMAIN_LAYER $src:$line -> $dst');
  }

  // Tầng data không được import presentation/.
  if (src.contains('/data/') && dst.contains('/presentation/')) {
    violations.add('DATA_TO_UI   $src:$line -> $dst');
  }

  // Ghi nhận cạnh liên feature (chỉ bỏ qua *_module.dart/routes ở tầng app).
  if (srcFeature != null) {
    final dstFeature = _featureOf(dst);
    featureEdges.putIfAbsent(srcFeature, () => <String>{});
    if (dstFeature != null && dstFeature != srcFeature) {
      featureEdges[srcFeature]!.add(dstFeature);
    }
  }
}

String _norm(String p) => p.replaceAll('\\', '/').replaceFirst(RegExp(r'^\./'), '');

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
      if (scc.length > 1) {
        cycles.add(scc.reversed.toList());
      }
    }
  }

  for (final v in graph.keys) {
    if (!indices.containsKey(v)) strongConnect(v);
  }
  return cycles;
}
