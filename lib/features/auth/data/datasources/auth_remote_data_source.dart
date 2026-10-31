import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/user_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Xác thực (`auth`).
abstract interface class AuthRemoteDataSource {
  /// Gọi `POST /api/auth/login`.
  Future<LoginResponseModel> login(LoginRequestModel request);

  /// Gọi `GET /api/auth/me` để lấy thông tin người dùng hiện tại.
  Future<UserModel> getMe();

  /// Gọi `POST /api/auth/me/password` để đổi mật khẩu.
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  });
}

/// Triển khai [AuthRemoteDataSource] sử dụng [ApiClient].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final data = await _apiClient.post(
      ApiEndpoints.login,
      data: request.toJson(),
    );
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi đăng nhập không hợp lệ.',
      );
    }
    return LoginResponseModel.fromJson(data);
  }

  @override
  Future<UserModel> getMe() async {
    final data = await _apiClient.get(ApiEndpoints.me);
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi thông tin phiên không hợp lệ.',
      );
    }
    return UserModel.fromJson(data);
  }

  @override
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await _apiClient.post(
      ApiEndpoints.changeMyPassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'Đã đổi mật khẩu. Vui lòng đăng nhập lại.';
  }
}
