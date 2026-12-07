import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

import 'api_config.dart';
import 'failure_mapper.dart';

/// Retry có giới hạn cho request ĐỌC (gia cố HN-R10).
///
/// SECURITY/RELIABILITY:
/// - KHÔNG retry POST/PUT/PATCH/DELETE (tránh ghi trùng đón trả trẻ, điểm danh, đơn nghỉ).
/// - KHÔNG retry `503 MAINTENANCE_MODE`, lỗi SSL (`badCertificate`), 401/403 hay request đã hủy.
/// - Giải mã đầy đủ `Retry-After` (delta-seconds + HTTP-date), tôn trọng tổng deadline request
///   (nếu `Retry-After` vượt deadline còn lại thì trả lỗi ngay, KHÔNG nén xuống 10s để dội server).
/// - Thời gian chờ backoff hủy ngay lập tức khi `CancelToken` bị hủy (đăng xuất / đổi phạm vi).
class RetryPolicyInterceptor extends Interceptor {
  RetryPolicyInterceptor({
    required Dio dio,
    Random? random,
    Future<void> Function(Duration)? delay,
    DateTime Function()? now,
    Duration? totalDeadline,
  }) : _dio = dio,
       _random = random ?? Random(),
       _customDelay = delay,
       _now = now ?? DateTime.now,
       _totalDeadline = totalDeadline ?? ApiConfig.maxReadTotalDeadline;

  final Dio _dio;
  final Random _random;
  final Future<void> Function(Duration)? _customDelay;
  final DateTime Function() _now;
  final Duration _totalDeadline;

  static const _attemptKey = 'retryAttempt';
  static const _startedAtKey = 'retryStartedAt';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra.putIfAbsent(_startedAtKey, () => _now().toUtc());
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (!shouldRetry(err) || attempt >= ApiConfig.maxReadRetries) {
      return handler.next(err);
    }

    final startedAt = (options.extra[_startedAtKey] as DateTime?) ?? _now().toUtc();
    options.extra[_startedAtKey] = startedAt;
    final elapsed = _now().toUtc().difference(startedAt);
    final remaining = _totalDeadline - elapsed;
    if (remaining <= Duration.zero) {
      return handler.next(err);
    }

    final wait = _computeBackoff(attempt, err);
    // RELIABILITY (HN-R10): Nếu server yêu cầu đợi lâu hơn deadline tổng còn lại,
    // tôn trọng server bằng cách dừng retry ngay thay vì nén xuống 10s.
    final budgetAfterWait = remaining - wait;
    if (wait > remaining || budgetAfterWait <= Duration.zero) {
      return handler.next(err);
    }

    final cancelled = await _waitCancellable(wait, options.cancelToken);
    if (cancelled || (options.cancelToken?.isCancelled ?? false)) {
      return handler.next(
        DioException.requestCancelled(requestOptions: options, reason: options.cancelToken?.cancelError?.error),
      );
    }

    final postWaitRemaining = _totalDeadline - _now().toUtc().difference(startedAt);
    final effectiveBudget = postWaitRemaining <= Duration.zero ? Duration.zero : postWaitRemaining;
    if (effectiveBudget <= Duration.zero) {
      return handler.next(err);
    }

    options.extra[_attemptKey] = attempt + 1;
    options.connectTimeout = _clampTimeout(options.connectTimeout, effectiveBudget);
    options.receiveTimeout = _clampTimeout(options.receiveTimeout, effectiveBudget);
    try {
      final response = await _dio.fetch<Object?>(options);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    } on Object catch (e, st) {
      return handler.next(DioException(requestOptions: options, error: e, stackTrace: st));
    }
  }

  static Duration _clampTimeout(Duration? current, Duration maxBudget) {
    if (current == null || current <= Duration.zero) return maxBudget;
    return current < maxBudget ? current : maxBudget;
  }

  /// Chỉ retry GET khi lỗi mạng tạm thời, 429 hoặc 5xx (trừ 501 và 503 MAINTENANCE_MODE).
  static bool shouldRetry(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    if (err.requestOptions.cancelToken?.isCancelled ?? false) return false;
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode ?? 0;
        if (status == 503 && _isMaintenanceBody(err.response?.data)) {
          return false;
        }
        return status == 429 || (status >= 500 && status != 501);
      default:
        return false;
    }
  }

  static bool _isMaintenanceBody(Object? body) {
    if (body is Map<Object?, Object?>) {
      return body['code'] == 'MAINTENANCE_MODE';
    }
    return false;
  }

  Duration _computeBackoff(int attempt, DioException err) {
    final retryAfter = parseRetryAfterHeader(err.response?.headers.value('retry-after'), now: _now);
    if (retryAfter != null) return retryAfter;
    final base = ApiConfig.retryBaseDelay.inMilliseconds * pow(2, attempt);
    final jitter = _random.nextInt(200);
    return Duration(milliseconds: base.toInt() + jitter);
  }

  Future<bool> _waitCancellable(Duration wait, CancelToken? cancelToken) {
    if (cancelToken?.isCancelled ?? false) return Future.value(true);
    if (wait <= Duration.zero) return Future.value(false);

    final completer = Completer<bool>();
    Timer? timer;

    void finish(bool cancelled) {
      if (!completer.isCompleted) {
        timer?.cancel();
        completer.complete(cancelled);
      }
    }

    if (cancelToken != null) {
      unawaited(cancelToken.whenCancel.then((_) => finish(true)));
    }

    final customDelay = _customDelay;
    if (customDelay != null) {
      unawaited(customDelay(wait).then((_) => finish(false), onError: (_) => finish(true)));
    } else {
      timer = Timer(wait, () => finish(false));
    }
    return completer.future;
  }
}
