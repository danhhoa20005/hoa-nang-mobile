import 'dart:developer' as developer;

import 'package:dio/dio.dart';

/// Log mạng tối giản cho development.
///
/// SECURITY: KHÔNG log header, query, body (chứa token, dữ liệu trẻ em, sức
/// khỏe, tài chính, tin nhắn). Chỉ log method + path + status + thời gian.
class RedactedLogInterceptor extends Interceptor {
  static const _startKey = 'logStart';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;
    handler.next(options);
  }

  @override
  void onResponse(Response<Object?> response, ResponseInterceptorHandler handler) {
    _log(response.requestOptions, response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(err.requestOptions, err.response?.statusCode, type: err.type.name);
    handler.next(err);
  }

  void _log(RequestOptions options, int? status, {String? type}) {
    final start = options.extra[_startKey] as int?;
    final ms = start == null ? '-' : '${DateTime.now().millisecondsSinceEpoch - start}ms';
    developer.log('${options.method} ${redactPath(options.path)} -> ${status ?? type} ($ms)', name: 'http');
  }

  /// Thay ObjectId trong path bằng `:id` để log không chứa định danh.
  static String redactPath(String path) => path.replaceAll(RegExp(r'[a-f0-9]{24}'), ':id');
}
