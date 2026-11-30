part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Ứng dụng khởi động: khôi phục phiên từ secure storage.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Người dùng gửi form đăng nhập.
final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.username, required this.password, this.schoolCode});

  final String username;
  final String password;
  final String? schoolCode;

  @override
  List<Object?> get props => [username, schoolCode];
}

/// Server báo phiên hết hạn/bị thu hồi (401 trên endpoint bảo vệ).
final class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired(this.failure);

  final UnauthorizedFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Người dùng chủ động đăng xuất.
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Mật khẩu vừa đổi thành công: backend tăng authVersion nên phải đăng nhập lại.
final class AuthPasswordChanged extends AuthEvent {
  const AuthPasswordChanged();
}

/// Người dùng tắt ô mã trường / thông báo lỗi đã xem.
final class AuthMessageDismissed extends AuthEvent {
  const AuthMessageDismissed();
}
