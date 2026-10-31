import '../entities/user.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Xác thực (`auth`).
///
/// Tầng `domain` và `presentation` chỉ làm việc qua hợp đồng này,
/// không phụ thuộc trực tiếp vào `Dio` hay `FlutterSecureStorage`.
abstract interface class AuthRepository {
  /// Đăng nhập bằng tên đăng nhập và mật khẩu qua `POST /api/auth/login`.
  ///
  /// Lưu JWT token vào kho bảo mật hệ điều hành và trả về thực thể [User].
  Future<User> login({required String username, required String password});

  /// Kiểm tra token đã lưu và gọi `GET /api/auth/me` để xác minh lại phiên.
  ///
  /// Trả về `null` nếu thiết bị chưa có token. Ném `AppException` nếu token hết hạn (401).
  Future<User?> restoreSession();

  /// Đổi mật khẩu tài khoản hiện tại qua `POST /api/auth/me/password`.
  ///
  /// Sau khi đổi thành công, máy chủ tăng `authVersion`, phương thức này
  /// sẽ xóa luôn token cũ trên thiết bị để buộc đăng nhập lại.
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Xóa token trong bộ nhớ bảo mật để kết thúc phiên đăng nhập.
  Future<void> logout();
}
