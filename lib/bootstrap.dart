import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/di/injector.dart';

/// Khởi tạo ứng dụng: cấu hình môi trường, DI, định dạng ngày tiếng Việt.
///
/// SECURITY: Lỗi không bắt được chỉ log loại lỗi (không log dữ liệu người dùng).
Future<void> bootstrap() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      final config = AppConfig.fromEnvironment();
      await initializeDateFormatting('vi');
      await initializeDateFormatting('en');
      await configureDependencies(config);
      FlutterError.onError = (details) {
        developer.log('FlutterError: ${details.exceptionAsString()}', name: 'app', stackTrace: details.stack);
      };
      runApp(const SchoolApp());
    },
    (error, stack) {
      developer.log('Uncaught: ${error.runtimeType}', name: 'app', stackTrace: stack);
    },
  );
}
