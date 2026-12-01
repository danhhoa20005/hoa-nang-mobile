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

  /// Gọi server thu hồi phiên (best-effort) rồi LUÔN xóa dữ liệu cục bộ.
  /// Khi [allDevices] = true, gửi `{ all: true }` để thu hồi mọi thiết bị.
  Future<void> logout({bool allDevices = false});

  /// Xóa phiên cục bộ mà không gọi server (phiên đã bị thu hồi/hết hạn).
  Future<void> clearLocalSession();
}
