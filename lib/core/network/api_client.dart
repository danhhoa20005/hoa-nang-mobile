import 'dart:async';

import 'package:dio/dio.dart';

import '../diagnostics/redacted_error_reporter.dart';
import '../errors/app_exception.dart';
import '../errors/failure.dart';
import '../result/cancellation.dart';
import 'api_config.dart';
import 'failure_mapper.dart';
import 'retry_policy.dart';

/// Callback khi server báo phiên không còn hợp lệ (401 hoặc 403 thu hồi phiên).
typedef UnauthorizedHandler = void Function(Failure failure);

/// Client HTTP duy nhất của ứng dụng, bọc Dio.
///
/// - Trả body JSON đã decode hoặc ném [AppException] chứa [Failure].
/// - SECURITY (`AUD-09`): áp đặt tổng hạn chót đơn điệu (monotonic deadline) cho toàn vòng đời
///   request (connect + send + receive + backoff) bằng bộ hẹn giờ hủy chủ động trên `CancelToken` riêng,
///   không ảnh hưởng request đồng thời khác.
/// - SECURITY: theo dõi mọi request đang chạy để [cancelAll] khi đăng xuất /
///   đổi phiên, tránh response của phiên cũ ghi vào state của phiên mới.
class ApiClient {
  ApiClient(this._dio, {Duration? readTotalDeadline, Duration? mutationTotalDeadline})
    : _readTotalDeadline = readTotalDeadline,
      _mutationTotalDeadline = mutationTotalDeadline;

  static const String _deadlineCancelReason = 'hn-total-deadline-exceeded';

  final Dio _dio;
  final Duration? _readTotalDeadline;
  final Duration? _mutationTotalDeadline;
  final Set<CancelToken> _inflight = <CancelToken>{};
  int _sessionGeneration = 0;
  UnauthorizedHandler? _onUnauthorized;
  void Function()? _onModuleGateDesync;
  UnauthorizedHandler? _onMaintenance;

  /// Thế hệ phiên hiện tại, tăng mỗi khi [cancelAll] / đổi tài khoản để chặn 401 trễ.
  int get sessionGeneration => _sessionGeneration;

  /// Origin của máy chủ API (vd `https://chaosin3d.io.vn`) dùng để nối đường dẫn ảnh tương đối.
  Uri? get baseOrigin {
    final raw = _dio.options.baseUrl.trim();
    if (raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    return Uri(scheme: uri.scheme, host: uri.host, port: uri.hasPort ? uri.port : null);
  }

  /// Đăng ký handler phiên hết hạn (do tầng session cung cấp).
  set onUnauthorized(UnauthorizedHandler? handler) => _onUnauthorized = handler;

  /// Đăng ký handler đồng bộ lại `enabledModules` khi nhận `403 MODULE_DISABLED_BY_SUPERADMIN`.
  set onModuleGateDesync(void Function()? handler) => _onModuleGateDesync = handler;

  /// Đăng ký handler hiển thị thông báo bảo trì toàn cục khi nhận `503 MAINTENANCE_MODE`.
  set onMaintenance(UnauthorizedHandler? handler) => _onMaintenance = handler;

  Future<Object?> get(
    String path, {
    Map<String, Object?>? query,
    Map<String, String>? headers,
    Cancellation? cancellation,
  }) => _send('GET', path, query: query, headers: headers, cancellation: cancellation);

  Future<Object?> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
    Cancellation? cancellation,
    bool skipAuth = false,
  }) => _send(
    'POST',
    path,
    body: body ?? const <String, Object?>{},
    headers: headers,
    cancellation: cancellation,
    skipAuth: skipAuth,
  );

  Future<Object?> put(String path, {Object? body, Map<String, String>? headers, Cancellation? cancellation}) =>
      _send('PUT', path, body: body ?? const <String, Object?>{}, headers: headers, cancellation: cancellation);

  Future<Object?> patch(String path, {Object? body, Map<String, String>? headers, Cancellation? cancellation}) =>
      _send('PATCH', path, body: body ?? const <String, Object?>{}, headers: headers, cancellation: cancellation);

  Future<Object?> delete(String path, {Map<String, String>? headers, Cancellation? cancellation}) =>
      _send('DELETE', path, headers: headers, cancellation: cancellation);

  /// Hủy các request nghiệp vụ đang bay mà chưa tăng [sessionGeneration], dùng ở bước đầu đăng xuất
  /// để đường thu hồi push thiết bị và `/auth/logout` vẫn chạy trong thế hệ phiên hiện tại trước khi xóa JWT (`KX-05`).
  void cancelInflightRequests([String reason = 'logout-draining']) {
    for (final token in _inflight.toList()) {
      token.cancel(reason);
    }
    _inflight.clear();
  }

  /// Hủy toàn bộ request đang chạy và tăng thế hệ phiên (hoàn tất đăng xuất, đổi tài khoản, hết phiên).
  void cancelAll() {
    _sessionGeneration++;
    cancelInflightRequests('session-reset');
  }

  Duration _resolveTotalDeadline(bool isMutation) {
    if (!isMutation) {
      if (_readTotalDeadline != null) return _readTotalDeadline;
      for (final interceptor in _dio.interceptors) {
        if (interceptor is RetryPolicyInterceptor) {
          return interceptor.totalDeadline;
        }
      }
      return ApiConfig.maxReadTotalDeadline;
    }
    if (_mutationTotalDeadline != null) return _mutationTotalDeadline;
    final connect = _dio.options.connectTimeout ?? ApiConfig.connectTimeout;
    final send = _dio.options.sendTimeout ?? ApiConfig.sendTimeout;
    final receive = _dio.options.receiveTimeout ?? ApiConfig.receiveTimeout;
    return connect + send + receive;
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
    Cancellation? cancellation,
    bool skipAuth = false,
  }) async {
    if (cancellation?.isCancelled ?? false) throw const AppException(CancelledFailure());
    final upperMethod = method.toUpperCase();
    final isMutation = upperMethod != 'GET';
    final generation = _sessionGeneration;
    final token = CancelToken();
    _inflight.add(token);
    var deadlineExceeded = false;

    final totalDeadline = _resolveTotalDeadline(isMutation);
    Timer? deadlineTimer;
    if (totalDeadline > Duration.zero) {
      deadlineTimer = Timer(totalDeadline, () {
        if (!token.isCancelled && !(cancellation?.isCancelled ?? false) && generation == _sessionGeneration) {
          deadlineExceeded = true;
          token.cancel(_deadlineCancelReason);
        }
      });
    }

    unawaited(
      cancellation?.whenCancelled.then((_) {
        if (!token.isCancelled) token.cancel('scope-changed');
      }),
    );

    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: _cleanQuery(query),
        cancelToken: token,
        options: Options(method: upperMethod, headers: headers, extra: {'skipAuth': skipAuth}),
      );
      // SECURITY (HN-R03): Kiểm tra thế hệ phiên kể cả với skipAuth (ví dụ login)
      // để phản hồi login cũ đến sau khi cancelAll() không thể ghi đè phiên mới.
      if (generation != _sessionGeneration || (cancellation?.isCancelled ?? false)) {
        throw const AppException(CancelledFailure());
      }
      return response.data;
    } on DioException catch (e) {
      // SECURITY (HN-008 / HN-R03): Request thuộc phiên cũ (trước khi cancelAll/đăng nhập mới)
      // không bao giờ được gọi onUnauthorized/onModuleGateDesync/onMaintenance lên phiên hiện tại.
      if (generation != _sessionGeneration || (cancellation?.isCancelled ?? false)) {
        throw const AppException(CancelledFailure());
      }
      final isDeadlineCancel =
          deadlineExceeded || (e.type == DioExceptionType.cancel && e.error == _deadlineCancelReason);
      final failure = isDeadlineCancel ? TimeoutFailure(isMutation: isMutation) : mapDioException(e);
      RedactedErrorReporter.instance.recordFailure(failure, rawRoute: path);
      if (!skipAuth && failure.isSessionInvalidated) {
        _onUnauthorized?.call(failure);
      } else if (!skipAuth && failure is ForbiddenFailure && failure.isModuleDisabled) {
        _onModuleGateDesync?.call();
      } else if (failure.isMaintenanceMode) {
        _onMaintenance?.call(failure);
      }
      throw AppException(failure);
    } finally {
      deadlineTimer?.cancel();
      _inflight.remove(token);
    }
  }

  static Map<String, Object?>? _cleanQuery(Map<String, Object?>? query) {
    if (query == null) return null;
    final cleaned = <String, Object?>{};
    query.forEach((key, value) {
      if (value == null) return;
      if (value is String && value.isEmpty) return;
      cleaned[key] = value;
    });
    return cleaned;
  }
}
