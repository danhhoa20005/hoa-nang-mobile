import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('school_mobile_gates_');
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  void writeFixture(String relPath, String content) {
    final file = File('${tempDir.path}/$relPath');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  ProcessResult runArch() => Process.runSync('dart', ['run', 'tools/check_architecture.dart', '--root', tempDir.path]);

  ProcessResult runMetrics({bool seed = false}) => Process.runSync('dart', [
    'run',
    'tools/check_quality_metrics.dart',
    '--root',
    tempDir.path,
    '--baseline',
    '${tempDir.path}/tools/quality_baseline.json',
    if (seed) '--seed',
  ]);

  group('check_architecture.dart — Falsifiability', () {
    test('đạt chuẩn với feature Clean Architecture + Full BLoC hợp lệ', () {
      writeFixture(
        'lib/features/sample/domain/sample_repo.dart',
        'abstract interface class SampleRepo { Future<String> load(); }\n',
      );
      writeFixture(
        'lib/features/sample/presentation/bloc/sample_bloc.dart',
        "import 'package:bloc/bloc.dart';\n"
            "import '../../domain/sample_repo.dart';\n"
            'class SampleBloc extends Bloc<Object, int> {\n'
            '  SampleBloc({required SampleRepo repo}) : _repo = repo, super(0);\n'
            '  final SampleRepo _repo;\n'
            '  Future<void> _onStart() async { await _repo.load(); }\n'
            '}\n',
      );
      writeFixture('test/sample_test.dart', 'void main() {}\n');

      final res = runArch();
      expect(res.exitCode, 0, reason: '${res.stdout}\n${res.stderr}');
    });

    test('chặn Cubit, UI_TO_DATA, DOMAIN_PKG, BLOC_UI_CONTROLLER, BLOC_PUBLIC_METHOD, PRINT, LINT_IGNORE, SKIP', () {
      writeFixture(
        'lib/features/bad/domain/bad_entity.dart',
        "import 'package:flutter/material.dart';\n"
            'class BadEntity {}\n',
      );
      writeFixture('lib/features/bad/data/bad_repo_impl.dart', 'class BadRepoImpl {}\n');
      writeFixture(
        'lib/features/bad/presentation/pages/bad_page.dart',
        "import '../../data/bad_repo_impl.dart';\n"
            'void f() {\n'
            '  // ignore: avoid_print\n'
            "  print('secret');\n"
            "  debugPrint('leak');\n"
            '  try {} catch (_) {}\n'
            '  const x = BadRepoImpl();\n'
            '}\n',
      );
      writeFixture(
        'lib/features/bad/presentation/bloc/wrong_name_bloc.dart',
        "import 'package:flutter/material.dart';\n"
            'class BadCubit extends Cubit<int> { BadCubit() : super(0); }\n'
            'class GoodNameBloc extends Bloc<Object, int> {\n'
            '  GoodNameBloc() : super(0);\n'
            '  final TextEditingController ctrl = TextEditingController();\n'
            '  void triggerDirectly() {}\n'
            '}\n',
      );
      writeFixture(
        'lib/core/network/bad_tls.dart',
        'void tls() { const badCertificateCallback = true; const u = "http://192.168.1.5/api"; }\n',
      );
      writeFixture('test/bad_test.dart', "void main() { test('x', () {}, ${'skip'}: true); }\n");

      final res = runArch();
      expect(res.exitCode, 1);
      final err = res.stderr.toString();
      expect(err, contains('DOMAIN_PKG'));
      expect(err, contains('UI_TO_DATA'));
      expect(err, contains('CUBIT'));
      expect(err, contains('BLOC_FLUTTER_UI'));
      expect(err, contains('BLOC_UI_CONTROLLER'));
      expect(err, contains('BLOC_FILE_NAMING'));
      expect(err, contains('BLOC_PUBLIC_METHOD'));
      expect(err, contains('PRINT'));
      expect(err, contains('DEBUG_PRINT'));
      expect(err, contains('LINT_IGNORE'));
      expect(err, contains('EMPTY_CATCH'));
      expect(err, contains('SECURITY_TLS_BYPASS'));
      expect(err, contains('SECURITY_LAN_IP'));
      expect(err, contains('SKIPPED_TEST'));
    });

    test('phát hiện phụ thuộc vòng tròn giữa 2 file (FILE_CYCLE)', () {
      writeFixture('lib/core/a.dart', "import 'b.dart';\nconst a = 1;\n");
      writeFixture('lib/core/b.dart', "import 'a.dart';\nconst b = 2;\n");

      final res = runArch();
      expect(res.exitCode, 1);
      expect(res.stderr.toString(), contains('FILE_CYCLE'));
    });
  });

  group('check_quality_metrics.dart — Limits & Baseline Ratchet', () {
    test('chặn file vượt ngưỡng cứng 350 dòng kể cả khi --seed', () {
      final longFile = List.generate(355, (i) => 'const v$i = $i;').join('\n');
      writeFixture('lib/core/too_long.dart', '$longFile\n');

      expect(runMetrics().exitCode, 1);
      expect(runMetrics(seed: true).exitCode, 1);
    });

    test('chặn hàm logic > 40 dòng, nesting > 4, > 3 positional params và giữ/siết baseline ratchet', () {
      final bodyLines = List.generate(44, (i) => '  final x$i = $i;').join('\n');
      writeFixture(
        'lib/features/x/domain/heavy.dart',
        'int bigFn(int a, int b, int c, int d) {\n'
            '$bodyLines\n'
            '  if (a > 0) {\n'
            '    if (b > 0) {\n'
            '      if (c > 0) {\n'
            '        if (d > 0) {\n'
            '          if (a + b > 0) {\n'
            '            return a;\n'
            '          }\n'
            '        }\n'
            '      }\n'
            '    }\n'
            '  }\n'
            '  return 0;\n'
            '}\n',
      );

      // Không có baseline → FAIL đầy đủ 3 chỉ số.
      final initial = runMetrics();
      expect(initial.exitCode, 1);
      final err = initial.stderr.toString();
      expect(err, contains('logic-function-length'));
      expect(err, contains('logic-nesting-depth'));
      expect(err, contains('positional-params'));

      // Seed baseline → chạy lại giữ nguyên mức cũ phải PASS (HELD).
      expect(runMetrics(seed: true).exitCode, 0);
      expect(runMetrics().exitCode, 0);

      // Làm hàm dài thêm 2 dòng → vượt trần baseline → phải FAIL (GREW).
      writeFixture(
        'lib/features/x/domain/heavy.dart',
        'int bigFn(int a, int b, int c, int d) {\n'
            '$bodyLines\n'
            '  final extra1 = 1;\n'
            '  final extra2 = 2;\n'
            '  if (a > 0) {\n'
            '    if (b > 0) {\n'
            '      if (c > 0) {\n'
            '        if (d > 0) {\n'
            '          if (a + b > 0) {\n'
            '            return a;\n'
            '          }\n'
            '        }\n'
            '      }\n'
            '    }\n'
            '  }\n'
            '  return 0;\n'
            '}\n',
      );
      final grew = runMetrics();
      expect(grew.exitCode, 1);
      expect(grew.stderr.toString(), contains('GREW'));
    });
  });
}
