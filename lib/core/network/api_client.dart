import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../error/dio_error_mapper.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';
import 'demo_sandbox_interceptor.dart';
import 'get_response_cache.dart';
import 'retry_interceptor.dart';
import 'sanitized_log_interceptor.dart';

/// Lớp khách HTTP duy nhất của ứng dụng Hoa Nắng Mobile.
///
/// Quản lý `baseUrl`, `timeout`, `AuthInterceptor`, `RetryInterceptor` (tự động thử lại
/// yêu cầu bất biến khi mạng chập chờn), `SanitizedLogInterceptor` và bộ nhớ đệm `GET`
/// ngắn hạn tự động làm mới khi có thao tác ghi (`POST`, `PUT`, `PATCH`).
class ApiClient {
  ApiClient({
    required AppConfig config,
    required TokenStorage tokenStorage,
    required void Function() onUnauthorized,
    void Function(bool isOnline)? onConnectivityChanged,
    GetResponseCache? responseCache,
    int maxRetries = 2,
    Duration retryBaseDelay = const Duration(milliseconds: 350),
    Dio? dio,
  }) : _cache = responseCache ?? GetResponseCache(),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.apiBaseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 20),
               sendTimeout: const Duration(seconds: 15),
               headers: const {
                 'Content-Type': 'application/json',
                 'Accept': 'application/json',
               },
             ),
           ) {
    _dio.interceptors.addAll([
      AuthInterceptor(
        tokenStorage: tokenStorage,
        onUnauthorized: () {
          _cache.clear();
          onUnauthorized();
        },
      ),
      DemoSandboxInterceptor(),
      RetryInterceptor(
        dio: _dio,
        maxRetries: maxRetries,
        baseDelay: retryBaseDelay,
        onConnectivityChanged: onConnectivityChanged,
      ),
      SanitizedLogInterceptor(enabled: kDebugMode),
    ]);
  }

  final Dio _dio;
  final GetResponseCache _cache;

  /// Xóa thủ công toàn bộ bộ nhớ đệm phản hồi `GET` (khi đổi tài khoản hoặc làm mới cưỡng bức).
  void clearCache() => _cache.clear();

  /// Thực hiện truy vấn `GET` và trả về dữ liệu JSON đã giải mã.
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool useCache = false,
  }) async {
    final cacheKey = GetResponseCache.buildKey(path, queryParameters);
    if (useCache) {
      final cached = _cache.read(cacheKey);
      if (cached != null) return cached;
    }
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      if (useCache && response.data != null) {
        _cache.write(cacheKey, response.data);
      }
      return response.data;
    } catch (error) {
      throw DioErrorMapper.map(error);
    }
  }

  /// Thực hiện yêu cầu `POST` tạo mới hoặc gửi hành động nghiệp vụ (tự động xóa đệm `GET`).
  Future<dynamic> post(
    String path, {
    Object? data,
    String? idempotencyKey,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        options: idempotencyKey != null
            ? Options(headers: {'Idempotency-Key': idempotencyKey})
            : null,
      );
      _cache.clear();
      return response.data;
    } catch (error) {
      throw DioErrorMapper.map(error);
    }
  }

  /// Thực hiện yêu cầu `PUT` cập nhật toàn phần hoặc lưu sổ chăm sóc (tự động xóa đệm `GET`).
  Future<dynamic> put(String path, {Object? data}) async {
    try {
      final response = await _dio.put<dynamic>(path, data: data);
      _cache.clear();
      return response.data;
    } catch (error) {
      throw DioErrorMapper.map(error);
    }
  }

  /// Thực hiện yêu cầu `PATCH` cập nhật một phần (tự động xóa đệm `GET`).
  Future<dynamic> patch(String path, {Object? data}) async {
    try {
      final response = await _dio.patch<dynamic>(path, data: data);
      _cache.clear();
      return response.data;
    } catch (error) {
      throw DioErrorMapper.map(error);
    }
  }
}
