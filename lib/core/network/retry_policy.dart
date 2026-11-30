import 'dart:math';

import 'package:dio/dio.dart';

import 'api_config.dart';

/// Retry có giới hạn cho request ĐỌC.
///
/// SECURITY/NOTE: Không retry POST/PUT/PATCH/DELETE vì backend chưa hỗ trợ
/// Idempotency-Key cho các endpoint mobile; gửi lại có thể ghi trùng (đón trả
/// trẻ, điểm danh, đơn nghỉ).
class RetryPolicyInterceptor extends Interceptor {
  RetryPolicyInterceptor({required Dio dio, Random? random, Future<void> Function(Duration)? delay})
    : _dio = dio,
      _random = random ?? Random(),
      _delay = delay ?? Future<void>.delayed;

  final Dio _dio;
  final Random _random;
  final Future<void> Function(Duration) _delay;

  static const _attemptKey = 'retryAttempt';

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (!shouldRetry(err) || attempt >= ApiConfig.maxReadRetries) {
      return handler.next(err);
    }
    await _delay(_backoff(attempt, err));
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);
    options.extra[_attemptKey] = attempt + 1;
    try {
      final response = await _dio.fetch<Object?>(options);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }

  /// Chỉ retry GET khi lỗi mạng tạm thời, 5xx (trừ 501) hoặc 429.
  static bool shouldRetry(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final code = err.response?.statusCode ?? 0;
        return code == 429 || (code >= 500 && code != 501);
      default:
        return false;
    }
  }

  Duration _backoff(int attempt, DioException err) {
    final retryAfter = int.tryParse(err.response?.headers.value('retry-after') ?? '');
    if (retryAfter != null) return Duration(seconds: retryAfter.clamp(1, 10));
    final base = ApiConfig.retryBaseDelay.inMilliseconds * pow(2, attempt);
    final jitter = _random.nextInt(200);
    return Duration(milliseconds: base.toInt() + jitter);
  }
}
