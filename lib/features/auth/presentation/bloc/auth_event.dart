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

/// Kiểm tra lại phiên với `GET /auth/me` khi ứng dụng quay lại từ nền.
final class AuthSessionRevalidated extends AuthEvent {
  const AuthSessionRevalidated();
}

/// Nhóm sự kiện kết thúc phiên — xử lý tuần tự trong cùng một bucket để
/// logout thủ công và 401/403 thu hồi phiên không đua nhau.
sealed class AuthSessionEndEvent extends AuthEvent {
  const AuthSessionEndEvent();
}

/// Server báo phiên hết hạn/bị thu hồi (401 hoặc 403 khóa/thu hồi tenant).
final class AuthSessionExpired extends AuthSessionEndEvent {
  const AuthSessionExpired(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Người dùng chủ động đăng xuất.
final class AuthLogoutRequested extends AuthSessionEndEvent {
  const AuthLogoutRequested();
}

/// Mật khẩu vừa đổi thành công: backend tăng authVersion nên phải đăng nhập lại.
final class AuthPasswordChanged extends AuthSessionEndEvent {
  const AuthPasswordChanged();
}

/// Người dùng chọn đăng nhập tài khoản khác từ màn hình lỗi khôi phục phiên.
final class AuthSwitchAccountRequested extends AuthSessionEndEvent {
  const AuthSwitchAccountRequested();
}

/// Người dùng tắt ô mã trường / thông báo lỗi đã xem.
final class AuthMessageDismissed extends AuthEvent {
  const AuthMessageDismissed();
}
