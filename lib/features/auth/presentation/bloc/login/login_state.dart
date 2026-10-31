import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';

/// Trạng thái tiến trình gửi biểu mẫu đăng nhập.
enum LoginSubmissionStatus {
  /// Trạng thái ban đầu khi mới mở màn hình hoặc đang nhập liệu.
  initial,

  /// Đang gửi yêu cầu `POST /api/auth/login` lên máy chủ (vô hiệu hóa nút bấm).
  submitting,

  /// Đăng nhập thành công, đã lưu token an toàn và nhận thông tin [User].
  success,

  /// Đăng nhập thất bại do lỗi đầu vào, sai thông tin (401), tài khoản bị khóa/chưa liên kết con (403) hoặc lỗi mạng.
  failure,
}

/// Trạng thái bất biến của [LoginBloc] phục vụ kết xuất trên [LoginForm].
final class LoginState extends Equatable {
  const LoginState({
    this.username = '',
    this.password = '',
    this.isPasswordObscured = true,
    this.status = LoginSubmissionStatus.initial,
    this.authenticatedUser,
    this.errorMessage,
  });

  /// Giá trị tên đăng nhập hiện tại (3-50 ký tự chữ, số, dấu chấm, gạch dưới/ngang).
  final String username;

  /// Giá trị mật khẩu hiện tại (tối thiểu 8 ký tự, tối đa 72 ký tự theo chuẩn backend).
  final String password;

  /// Cờ ẩn/hiện mật khẩu trên ô nhập liệu.
  final bool isPasswordObscured;

  /// Trạng thái gửi yêu cầu đăng nhập hiện tại.
  final LoginSubmissionStatus status;

  /// Thông tin người dùng đã xác thực thành công để chuyển cho `SessionBloc`.
  final User? authenticatedUser;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng khi [status] là [LoginSubmissionStatus.failure].
  final String? errorMessage;

  /// Kiểm tra nhanh biểu mẫu đã đủ điều kiện cơ bản để cho phép nhấn nút "Đăng nhập".
  bool get canSubmit =>
      username.trim().isNotEmpty &&
      password.isNotEmpty &&
      status != LoginSubmissionStatus.submitting;

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  LoginState copyWith({
    String? username,
    String? password,
    bool? isPasswordObscured,
    LoginSubmissionStatus? status,
    User? authenticatedUser,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      isPasswordObscured: isPasswordObscured ?? this.isPasswordObscured,
      status: status ?? this.status,
      authenticatedUser: authenticatedUser ?? this.authenticatedUser,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    username,
    password,
    isPasswordObscured,
    status,
    authenticatedUser,
    errorMessage,
  ];
}
