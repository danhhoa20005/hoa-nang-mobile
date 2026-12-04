import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/di/injector.dart';
import 'core/logging/redacted_logger.dart';

/// Khởi tạo ứng dụng: cấu hình môi trường, edge-to-edge (HN-004), DI và bộ bắt lỗi che PII (HN-011).
///
/// SECURITY: Mọi lỗi không bắt được (`FlutterError.onError`, `PlatformDispatcher.instance.onError`,
/// `runZonedGuarded`) đều đi qua [RedactedLogger.log] để không rò rỉ dữ liệu người dùng.
Future<void> bootstrap() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
        ),
      );
      final config = AppConfig.fromEnvironment();
      await initializeDateFormatting('vi');
      await initializeDateFormatting('en');
      await configureDependencies(config);
      RedactedLogger.installGlobalErrorHandlers();
      runApp(const SchoolApp());
    },
    (error, stack) {
      RedactedLogger.log('Uncaught: ${error.runtimeType}', name: 'app', error: error, stackTrace: stack);
    },
  );
}
