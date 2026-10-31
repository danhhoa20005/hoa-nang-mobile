import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Tác vụ nghiệp vụ: Khôi phục và xác minh lại phiên đăng nhập hiện tại
/// thông qua `GET /api/auth/me` khi khởi động ứng dụng.
class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  /// Trả về [User] nếu có phiên hợp lệ, hoặc `null` nếu chưa đăng nhập.
  Future<User?> call() {
    return _repository.restoreSession();
  }
}
