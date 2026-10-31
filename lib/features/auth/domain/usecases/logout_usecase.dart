import '../repositories/auth_repository.dart';

/// Tác vụ nghiệp vụ: Đăng xuất và xóa sạch token bảo mật trên thiết bị.
class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  /// Xóa thông tin phiên đăng nhập hiện tại.
  Future<void> call() {
    return _repository.logout();
  }
}
