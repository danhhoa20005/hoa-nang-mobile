import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';
import '../result/cancellation.dart';
import 'failure_mapper.dart';

/// Callback khi server báo phiên không còn hợp lệ (401 trên endpoint bảo vệ).
typedef UnauthorizedHandler = void Function(UnauthorizedFailure failure);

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
  UnauthorizedHandler? _onUnauthorized;

  /// Đăng ký handler phiên hết hạn (do tầng session cung cấp).
  set onUnauthorized(UnauthorizedHandler? handler) => _onUnauthorized = handler;

  Future<Object?> get(String path, {Map<String, Object?>? query, Cancellation? cancellation}) =>
      _send('GET', path, query: query, cancellation: cancellation);

  Future<Object?> post(String path, {Object? body, Cancellation? cancellation, bool skipAuth = false}) =>
      _send('POST', path, body: body ?? const <String, Object?>{}, cancellation: cancellation, skipAuth: skipAuth);

  Future<Object?> put(String path, {Object? body, Cancellation? cancellation}) =>
      _send('PUT', path, body: body ?? const <String, Object?>{}, cancellation: cancellation);

  Future<Object?> patch(String path, {Object? body, Cancellation? cancellation}) =>
      _send('PATCH', path, body: body ?? const <String, Object?>{}, cancellation: cancellation);

  Future<Object?> delete(String path, {Cancellation? cancellation}) =>
      _send('DELETE', path, cancellation: cancellation);

  /// Hủy toàn bộ request đang chạy (đăng xuất, phiên hết hạn).
  void cancelAll() {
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
    Cancellation? cancellation,
    bool skipAuth = false,
  }) async {
    if (cancellation?.isCancelled ?? false) throw const AppException(CancelledFailure());
    final token = CancelToken();
    _inflight.add(token);
    unawaited(cancellation?.whenCancelled.then((_) => token.cancel('scope-changed')));
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: _cleanQuery(query),
        cancelToken: token,
        options: Options(method: method, extra: {'skipAuth': skipAuth}),
      );
      return response.data;
    } on DioException catch (e) {
      final failure = mapDioException(e);
      if (failure is UnauthorizedFailure && !skipAuth && failure.isSessionInvalid) {
        _onUnauthorized?.call(failure);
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
