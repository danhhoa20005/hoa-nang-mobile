import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của luồng Đăng nhập ([LoginBloc]).
///
/// Mọi thao tác trên [LoginForm] phải phát sự kiện kế thừa từ lớp này,
/// tuyệt đối không xử lý nghiệp vụ trực tiếp trên giao diện.
sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện phát ra khi người dùng thay đổi nội dung ô Tên đăng nhập trên [LoginForm].
///
/// - **Dữ liệu**: [username] là chuỗi người dùng vừa nhập.
/// - **Kết quả**: Cập nhật [LoginState.username] và xóa thông báo lỗi cũ (nếu có).
final class LoginUsernameChanged extends LoginEvent {
  const LoginUsernameChanged(this.username);

  /// Tên đăng nhập người dùng vừa gõ vào ô nhập liệu.
  final String username;

  @override
  List<Object?> get props => [username];
}

/// Sự kiện phát ra khi người dùng thay đổi nội dung ô Mật khẩu trên [LoginForm].
///
/// - **Dữ liệu**: [password] là mật khẩu hiện tại trong ô nhập.
/// - **Kết quả**: Cập nhật [LoginState.password] và xóa thông báo lỗi cũ  (nếu có).
final class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.password);

  /// Mật khẩu người dùng vừa gõ vào ô nhập liệu.
  final String password;

  @override
  List<Object?> get props => [password];
}

/// Sự kiện phát ra khi người dùng nhấn biểu tượng Ẩn/Hiện mật khẩu trên [LoginForm].
///
/// - **Kết quả**: Đảo trạng thái [LoginState.isPasswordObscured].
final class LoginPasswordVisibilityToggled extends LoginEvent {
  const LoginPasswordVisibilityToggled();
}

/// Sự kiện phát ra khi người dùng nhấn nút "Đăng nhập" trên [LoginForm].
///
/// - **Điều kiện chặn**: Bỏ qua nếu [LoginState.status] đang là [LoginSubmissionStatus.submitting].
/// - **Kết quả**: Gọi `LoginUseCase` tới `POST /api/auth/login`. Nếu thành công thì phát
///   `LoginSubmissionStatus.success` kèm thực thể `User`; nếu thất bại (401/403/mất mạng)
///   thì phát `LoginSubmissionStatus.failure` kèm thông báo tiếng Việt.
final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}
