import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';

/// Nguồn dữ liệu xác thực từ API `/auth/*`.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._client);

  final ApiClient _client;

  /// SECURITY: request login không gắn token cũ (skipAuth) để tránh nhầm phiên.
  Future<JsonMap> login({required String username, required String password, String? schoolCode}) async {
    final body = await _client.post(
      ApiEndpoints.login,
      skipAuth: true,
      body: {'username': username, 'password': password, 'schoolCode': ?schoolCode},
    );
    return requireMap(body);
  }

  Future<JsonMap> me() async => requireMap(await _client.get(ApiEndpoints.me));

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final body = await _client.post(
      ApiEndpoints.changePassword,
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    // NOTE: xác minh JSON hợp lệ để không coi 200 HTML từ proxy là đổi mật khẩu thành công.
    requireMap(body);
  }

  /// Gọi `POST /auth/logout`; khi [allDevices] = true backend tăng `authVersion`
  /// để thu hồi toàn bộ thiết bị đang đăng nhập (khớp `schoolAuthController.js:406-442`).
  Future<void> logout({bool allDevices = false, Cancellation? cancellation}) async {
    await _client.post(ApiEndpoints.logout, body: allDevices ? const {'all': true} : null, cancellation: cancellation);
  }
}
