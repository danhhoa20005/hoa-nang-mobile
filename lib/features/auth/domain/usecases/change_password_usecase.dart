import 'package:equatable/equatable.dart';
import '../repositories/auth_repository.dart';

/// Tham số đầu vào cho tác vụ đổi mật khẩu [ChangePasswordUseCase].
class ChangePasswordParams extends Equatable {
  const ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

/// Tác vụ nghiệp vụ: Đổi mật khẩu của tài khoản đang đăng nhập
/// qua `POST /api/auth/me/password`.
class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);

  final AuthRepository _repository;

  /// Thực thi đổi mật khẩu và trả về thông báo xác nhận từ máy chủ.
  Future<String> call(ChangePasswordParams params) {
    return _repository.changeMyPassword(
      currentPassword: params.currentPassword,
      newPassword: params.newPassword,
    );
  }
}
