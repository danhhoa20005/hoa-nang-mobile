import '../../../../core/error/app_exception.dart';
import 'user_model.dart';

/// Mô hình phản hồi từ `POST /api/auth/login` (`{ message, user, token }`).
class LoginResponseModel {
  const LoginResponseModel({
    required this.token,
    required this.user,
    required this.message,
  });

  final String token;
  final UserModel user;
  final String message;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final token = (json['token'] ?? '').toString().trim();
    final rawUser = json['user'];

    if (token.isEmpty || rawUser is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage:
            'Phản hồi đăng nhập thiếu mã phiên hoặc thông tin tài khoản.',
      );
    }

    return LoginResponseModel(
      token: token,
      user: UserModel.fromJson(rawUser),
      message: (json['message'] ?? 'Đăng nhập thành công').toString(),
    );
  }
}
