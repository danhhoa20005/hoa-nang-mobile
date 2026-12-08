import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

import 'api_config.dart';
import 'failure_mapper.dart';

/// Retry có giới hạn cho request ĐỌC (gia cố `AUD-09` & `HN-R10`).
///
/// SECURITY/RELIABILITY:
/// - KHÔNG retry POST/PUT/PATCH/DELETE (tránh ghi trùng đón trả trẻ, điểm danh, đơn nghỉ).
/// - KHÔNG retry `503 MAINTENANCE_MODE`, lỗi SSL (`badCertificate`), 401/403 hay request đã hủy.
/// - Đo tổng ngân sách thời gian bằng đồng hồ đơn điệu (`Stopwatch` hoặc `monotonicElapsed` truyền vào test)
///   để miễn nhiễm 100% với hiện tượng nhảy giờ hệ thống (NTP / đổi múi giờ / lùi giờ).
/// - Giải mã đầy đủ `Retry-After` (delta-seconds + HTTP-date), tôn trọng tổng deadline request.
/// - Thời gian chờ backoff hủy ngay lập tức khi `CancelToken` bị hủy (đăng xuất / đổi phạm vi / chạm deadline).
class RetryPolicyInterceptor extends Interceptor {
  RetryPolicyInterceptor({
    required Dio dio,
    Random? random,
    Future<void> Function(Duration)? delay,
    DateTime Function()? now,
    Duration Function()? monotonicElapsed,
    Duration? totalDeadline,
  }) : _dio = dio,
       _random = random ?? Random(),
       _customDelay = delay,
       _hasCustomNow = now != null,
       _now = now ?? DateTime.now,
       _monotonicElapsed = monotonicElapsed,
       _totalDeadline = totalDeadline ?? ApiConfig.maxReadTotalDeadline;

  final Dio _dio;
  final Random _random;
  final Future<void> Function(Duration)? _customDelay;
  final bool _hasCustomNow;
  final DateTime Function() _now;
  final Duration Function()? _monotonicElapsed;
  final Duration _totalDeadline;

  /// Tổng thời gian tối đa cho phép 1 request đọc (chia sẻ cho `ApiClient` để đặt bộ đếm hủy chủ động).
  Duration get totalDeadline => _totalDeadline;

  static const String _attemptKey = 'retryAttempt';
  static const String _stopwatchKey = 'retryStopwatch';
  static const String _startMonotonicKey = 'retryStartMonotonic';
  static const String _startVirtualWallKey = 'retryStartVirtualWall';

  Duration _elapsedFor(RequestOptions options) {
    final customClock = _monotonicElapsed;
    if (customClock != null) {
      final start = options.extra[_startMonotonicKey] as Duration?;
      if (start == null) return Duration.zero;
      final diff = customClock() - start;
      return diff.isNegative ? Duration.zero : diff;
    }
    final sw = options.extra[_stopwatchKey] as Stopwatch?;
    final swElapsed = sw?.elapsed ?? Duration.zero;
    if (_customDelay != null && _hasCustomNow) {
      final startWall = options.extra[_startVirtualWallKey] as DateTime?;
      if (startWall != null) {
        final virtualDiff = _now().difference(startWall);
        if (!virtualDiff.isNegative && virtualDiff > swElapsed) {
          return virtualDiff;
        }
      }
    }
    return swElapsed;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_monotonicElapsed != null) {
      options.extra.putIfAbsent(_startMonotonicKey, _monotonicElapsed);
    } else {
      options.extra.putIfAbsent(_stopwatchKey, () => Stopwatch()..start());
      if (_customDelay != null && _hasCustomNow) {
        options.extra.putIfAbsent(_startVirtualWallKey, _now);
      }
    }
    final remaining = _totalDeadline - _elapsedFor(options);
    if (options.method.toUpperCase() == 'GET' && remaining > Duration.zero) {
      options.connectTimeout = _clampTimeout(options.connectTimeout, remaining);
      options.sendTimeout = _clampTimeout(options.sendTimeout, remaining);
      options.receiveTimeout = _clampTimeout(options.receiveTimeout, remaining);
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (!shouldRetry(err) || attempt >= ApiConfig.maxReadRetries) {
      return handler.next(err);
    }

    final elapsed = _elapsedFor(options);
    final remaining = _totalDeadline - elapsed;
    if (remaining <= Duration.zero) {
      return handler.next(err);
    }

    final wait = _computeBackoff(attempt, err);
    // RELIABILITY (HN-R10 / AUD-09): Nếu server yêu cầu đợi lâu hơn deadline tổng còn lại,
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

    final postWaitRemaining = _totalDeadline - _elapsedFor(options);
    final effectiveBudget = postWaitRemaining <= Duration.zero ? Duration.zero : postWaitRemaining;
    if (effectiveBudget <= Duration.zero) {
      return handler.next(err);
    }

    options.extra[_attemptKey] = attempt + 1;
    options.connectTimeout = _clampTimeout(options.connectTimeout, effectiveBudget);
    options.sendTimeout = _clampTimeout(options.sendTimeout, effectiveBudget);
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
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode ?? 0;
        if (_isNonRetryableErrorBody(err.response?.data)) {
          return false;
        }
        return status == 429 || (status >= 500 && status != 501);
      default:
        return false;
    }
  }

  static bool _isNonRetryableErrorBody(Object? body) {
    if (body is Map<Object?, Object?>) {
      final code = body['code'];
      return code == 'MAINTENANCE_MODE' ||
          code == 'CLIENT_UPDATE_REQUIRED' ||
          code == 'API_VERSION_UNSUPPORTED' ||
          code == 'UPGRADE_REQUIRED';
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
