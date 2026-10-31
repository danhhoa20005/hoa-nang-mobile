import 'dart:async';
import 'package:dio/dio.dart';

/// Interceptor tự động thử lại (Exponential Backoff Retry) khi gặp lỗi mạng tạm thời
/// (`timeout`, `connectionError`, `502`, `503`, `504`) đối với các yêu cầu bất biến
/// (`GET` hoặc yêu cầu ghi có đính kèm `Idempotency-Key`).
///
/// Đồng thời phát tín hiệu trạng thái kết nối mạng (`onConnectivityChanged`)
/// để giao diện hiển thị hoặc ẩn biểu ngữ mất kết nối thời gian thực.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 350),
    this.onConnectivityChanged,
  });

  final Dio dio;
  final int maxRetries;
  final Duration baseDelay;
  final void Function(bool isOnline)? onConnectivityChanged;

  static const String _retryCountKey = 'x_retry_count';

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    onConnectivityChanged?.call(true);
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (_isNetworkDisconnection(err)) {
      onConnectivityChanged?.call(false);
    } else if (err.response != null) {
      onConnectivityChanged?.call(true);
    }

    final options = err.requestOptions;
    final currentAttempt = (options.extra[_retryCountKey] as int?) ?? 0;

    if (currentAttempt < maxRetries && _shouldRetry(err)) {
      final nextAttempt = currentAttempt + 1;
      options.extra[_retryCountKey] = nextAttempt;
      final delayMs = baseDelay.inMilliseconds * (1 << (nextAttempt - 1));
      if (delayMs > 0) {
        await Future<void>.delayed(Duration(milliseconds: delayMs));
      }
      try {
        final response = await dio.fetch<dynamic>(options);
        onConnectivityChanged?.call(true);
        return handler.resolve(response);
      } on DioException catch (retryErr) {
        return handler.next(retryErr);
      }
    }

    handler.next(err);
  }

  bool _isNetworkDisconnection(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout;
  }

  bool _shouldRetry(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    final hasIdempotencyKey =
        (err.requestOptions.headers['Idempotency-Key'] as String?)
            ?.trim()
            .isNotEmpty ??
        false;
    final isIdempotent = method == 'GET' || hasIdempotencyKey;
    if (!isIdempotent) return false;

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }

    final statusCode = err.response?.statusCode;
    return statusCode == 502 || statusCode == 503 || statusCode == 504;
  }
}
