import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của luồng Đổi mật khẩu ([ChangePasswordBloc]).
sealed class ChangePasswordEvent extends Equatable {
  const ChangePasswordEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện phát ra khi người dùng nhập mật khẩu hiện tại trên `ChangePasswordForm`.
///
/// - **Dữ liệu**: [currentPassword] là chuỗi mật khẩu đang dùng.
/// - **Kết quả**: Cập nhật [ChangePasswordState.currentPassword] và xóa lỗi cũ.
final class CurrentPasswordChanged extends ChangePasswordEvent {
  const CurrentPasswordChanged(this.currentPassword);

  final String currentPassword;

  @override
  List<Object?> get props => [currentPassword];
}

/// Sự kiện phát ra khi người dùng nhập mật khẩu mới trên `ChangePasswordForm`.
///
/// - **Dữ liệu**: [newPassword] là mật khẩu mới (8-72 ký tự).
/// - **Kết quả**: Cập nhật [ChangePasswordState.newPassword] và xóa lỗi cũ.
final class NewPasswordChanged extends ChangePasswordEvent {
  const NewPasswordChanged(this.newPassword);

  final String newPassword;

  @override
  List<Object?> get props => [newPassword];
}

/// Sự kiện phát ra khi người dùng nhập lại mật khẩu mới để xác nhận.
///
/// - **Dữ liệu**: [confirmPassword] là chuỗi nhập lại mật khẩu mới.
/// - **Kết quả**: Cập nhật [ChangePasswordState.confirmPassword] và xóa lỗi cũ.
final class ConfirmPasswordChanged extends ChangePasswordEvent {
  const ConfirmPasswordChanged(this.confirmPassword);

  final String confirmPassword;

  @override
  List<Object?> get props => [confirmPassword];
}

/// Sự kiện phát ra khi người dùng nhấn nút "Cập nhật mật khẩu" trên `ChangePasswordForm`.
///
/// - **Điều kiện**: Kiểm tra mật khẩu mới 8-72 ký tự, khác mật khẩu cũ và khớp xác nhận.
/// - **Kết quả**: Gọi `ChangePasswordUseCase` (`POST /api/auth/me/password`). Nếu thành công,
///   phát trạng thái `submitted` để `SessionBloc` đăng xuất và yêu cầu đăng nhập lại.
final class ChangePasswordSubmitted extends ChangePasswordEvent {
  const ChangePasswordSubmitted();
}
