import 'package:dio/dio.dart';

import '../localization/app_locale.dart';
import '../storage/token_storage.dart';

/// Gắn `Authorization: Bearer` cho request tới đúng host API.
///
/// SECURITY: Token chỉ gửi tới host/scheme/port của base URL đã cấu hình để
/// tránh rò rỉ JWT khi gặp redirect hoặc URL tuyệt đối tới host lạ.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required TokenStorage tokenStorage, required Uri apiUri})
    : _tokenStorage = tokenStorage,
      _apiUri = apiUri;

  final TokenStorage _tokenStorage;
  final Uri _apiUri;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final target = options.uri;
    final sameOrigin = target.scheme == _apiUri.scheme && target.host == _apiUri.host && target.port == _apiUri.port;
    if (sameOrigin) {
      options.headers['Accept-Language'] ??= AppLocale.languageCode;
    }
    if (sameOrigin && options.extra['skipAuth'] != true) {
      final token = await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        options.headers.remove('Authorization');
      }
    } else {
      options.headers.remove('Authorization');
    }
    handler.next(options);
  }
}
