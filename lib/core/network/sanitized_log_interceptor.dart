import 'dart:developer' as developer;
import 'package:dio/dio.dart';

/// Interceptor ghi nhận thông tin chẩn đoán HTTP an toàn (Zero-Leakage Telemetry).
///
/// Tự động đo thời gian phản hồi (`ms`) và che dấu hoàn toàn các trường nhạy cảm
/// (`Authorization`, `password`, `currentPassword`, `newPassword`, `token`).
class SanitizedLogInterceptor extends Interceptor {
  SanitizedLogInterceptor({this.enabled = false});

  final bool enabled;
  static const String _startTimeKey = 'x_request_start_ms';
  static const Set<String> _sensitiveKeys = <String>{
    'password',
    'currentpassword',
    'newpassword',
    'token',
    'accesstoken',
    'authorization',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
      developer.log(
        '--> ${options.method} ${options.path}',
        name: 'HoaNangHttp',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled) {
      final elapsed = _calculateElapsedMs(response.requestOptions);
      developer.log(
        '<-- ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.path} (${elapsed}ms)',
        name: 'HoaNangHttp',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      final elapsed = _calculateElapsedMs(err.requestOptions);
      developer.log(
        '<-- ERROR ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.method} ${err.requestOptions.path} (${elapsed}ms)',
        name: 'HoaNangHttp',
      );
    }
    handler.next(err);
  }

  /// Làm sạch bản đồ dữ liệu trước khi hiển thị chẩn đoán để chống lộ thông tin nhạy cảm.
  static Map<String, dynamic> redactMap(Map<String, dynamic> raw) {
    final sanitized = <String, dynamic>{};
    raw.forEach((key, value) {
      if (_sensitiveKeys.contains(key.toLowerCase())) {
        sanitized[key] = '***REDACTED***';
      } else if (value is Map<String, dynamic>) {
        sanitized[key] = redactMap(value);
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }

  int _calculateElapsedMs(RequestOptions options) {
    final start = options.extra[_startTimeKey] as int?;
    if (start == null) return 0;
    return DateTime.now().millisecondsSinceEpoch - start;
  }
}
