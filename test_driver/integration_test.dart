import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Driver dùng với `flutter drive` để lưu ảnh chụp màn hình thật từ thiết bị/emulator
/// và xuất số liệu hiệu năng JSON (`reportData`) vào `docs/final_audit/evidence/`.
Future<void> main() async {
  final screenshotDir = Directory(
    Platform.environment['SCREENSHOT_OUT_DIR'] ?? 'docs/final_audit/evidence/screenshots',
  );
  if (!screenshotDir.existsSync()) {
    screenshotDir.createSync(recursive: true);
  }
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? args]) async {
      final file = File('${screenshotDir.path}/$name.png');
      file.writeAsBytesSync(bytes);
      return true;
    },
    responseDataCallback: (Map<String, dynamic>? data) async {
      if (data == null || data.isEmpty) return;
      final sanitized = Map<String, dynamic>.from(data)..remove('screenshots');
      if (sanitized.isEmpty) return;
      final outPath = Platform.environment['PERF_OUT_PATH'] ?? 'docs/final_audit/evidence/perf_driver_data.json';
      final file = File(outPath);
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(sanitized));
    },
  );
}
