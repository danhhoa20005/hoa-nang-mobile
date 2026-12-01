import '../../../../core/result/result.dart';
import '../entities/auth_entities.dart';

/// Hợp đồng xác thực. Triển khai ở tầng data.
abstract interface class AuthRepository {
  /// Đăng nhập; lưu token an toàn khi thành công.
  Future<Result<AuthSession>> login(LoginCredentials credentials);

  /// Khôi phục phiên từ token đã lưu bằng `GET /auth/me`.
  /// Trả `Result.success(null)` khi chưa có token.
  Future<Result<AuthSession?>> restoreSession();

  Future<Result<void>> changePassword({required String currentPassword, required String newPassword});

  /// Gọi server thu hồi phiên rồi LUÔN xóa dữ liệu cục bộ và trả [LogoutOutcome]
  /// phản ánh trung thực trạng thái xóa cục bộ + thu hồi từ xa (HN-R02).
  /// Khi [allDevices] = true, gửi `{ all: true }` để thu hồi mọi thiết bị.
  Future<LogoutOutcome> logout({bool allDevices = false});

  /// Xóa phiên cục bộ mà không gọi server (phiên đã bị thu hồi/hết hạn).
  /// Trả `true` nếu bộ nhớ bảo mật đã xóa sạch, `false` nếu xóa đĩa lỗi (cache vẫn đã xóa).
  Future<bool> clearLocalSession();
}
