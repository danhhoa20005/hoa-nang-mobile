import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../storage/token_storage.dart';

/// Interceptor tự động gắn `Authorization: Bearer <token>` vào mọi yêu cầu
/// và phát tín hiệu thu hồi phiên khi máy chủ trả về mã `401 Unauthorized`.
///
/// Lưu ý: Với mã `403 Forbidden`, interceptor tuyệt đối KHÔNG xóa phiên đăng nhập.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._tokenStorage, required this._onUnauthorized});

  final TokenStorage _tokenStorage;
  final void Function() _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path != ApiEndpoints.login) {
      final token = await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestPath = err.requestOptions.path;

    // Nếu 401 xảy ra ngoài màn hình đăng nhập -> token hết hạn hoặc authVersion đã tăng.
    if (statusCode == 401 && requestPath != ApiEndpoints.login) {
      await _tokenStorage.clearToken();
      _onUnauthorized();
    }
    handler.next(err);
  }
}
