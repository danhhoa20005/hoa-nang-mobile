import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';
import '../result/cancellation.dart';
import 'failure_mapper.dart';

/// Callback khi server báo phiên không còn hợp lệ (401 hoặc 403 thu hồi phiên).
typedef UnauthorizedHandler = void Function(Failure failure);

/// Client HTTP duy nhất của ứng dụng, bọc Dio.
///
/// - Trả body JSON đã decode hoặc ném [AppException] chứa [Failure].
/// - SECURITY: theo dõi mọi request đang chạy để [cancelAll] khi đăng xuất /
///   đổi phiên, tránh response của phiên cũ ghi vào state của phiên mới.
/// - Không log body/token; log debug chỉ gồm method, path, status.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;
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

  /// Hủy toàn bộ request đang chạy và tăng thế hệ phiên (đăng xuất, đổi tài khoản, hết phiên).
  void cancelAll() {
    _sessionGeneration++;
    for (final token in _inflight.toList()) {
      token.cancel('session-reset');
    }
    _inflight.clear();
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
    final generation = _sessionGeneration;
    final token = CancelToken();
    _inflight.add(token);
    unawaited(cancellation?.whenCancelled.then((_) => token.cancel('scope-changed')));
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: _cleanQuery(query),
        cancelToken: token,
        options: Options(method: method, headers: headers, extra: {'skipAuth': skipAuth}),
      );
      // SECURITY (HN-R03): Kiểm tra thế hệ phiên kể cả với skipAuth (ví dụ login)
      // để phản hồi login cũ đến sau khi cancelAll() không thể ghi đè phiên mới.
      if (generation != _sessionGeneration) {
        throw const AppException(CancelledFailure());
      }
      return response.data;
    } on DioException catch (e) {
      // SECURITY (HN-008 / HN-R03): Request thuộc phiên cũ (trước khi cancelAll/đăng nhập mới)
      // không bao giờ được gọi onUnauthorized/onModuleGateDesync/onMaintenance lên phiên hiện tại.
      if (generation != _sessionGeneration) {
        throw const AppException(CancelledFailure());
      }
      final failure = mapDioException(e);
      if (!skipAuth && failure.isSessionInvalidated) {
        _onUnauthorized?.call(failure);
      } else if (!skipAuth && failure is ForbiddenFailure && failure.isModuleDisabled) {
        _onModuleGateDesync?.call();
      } else if (failure.isMaintenanceMode) {
        _onMaintenance?.call(failure);
      }
      throw AppException(failure);
    } finally {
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
