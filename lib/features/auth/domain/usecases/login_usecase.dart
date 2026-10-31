import 'package:equatable/equatable.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Tham số đầu vào cho tác vụ đăng nhập [LoginUseCase].
class LoginParams extends Equatable {
  const LoginParams({required this.username, required this.password});

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

/// Tác vụ nghiệp vụ: Đăng nhập tài khoản Phụ huynh hoặc Giáo viên.
///
/// Mỗi `UseCase` đặt trong 1 file độc lập theo quy tắc `R04`.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  /// Thực thi đăng nhập và trả về [User] đã được máy chủ xác thực.
  Future<User> call(LoginParams params) {
    return _repository.login(
      username: params.username.trim(),
      password: params.password,
    );
  }
}
