import 'package:equatable/equatable.dart';

/// Trạng thái tiến trình gửi biểu mẫu đổi mật khẩu.
enum ChangePasswordStatus {
  /// Đang nhập liệu ban đầu.
  initial,

  /// Đang gửi yêu cầu `POST /api/auth/me/password`.
  submitting,

  /// Đổi mật khẩu thành công (token cũ đã bị xóa do `authVersion` tăng).
  submitted,

  /// Đổi mật khẩu thất bại.
  failure,
}

/// Trạng thái bất biến của [ChangePasswordBloc].
final class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.status = ChangePasswordStatus.initial,
    this.message,
  });

  /// Mật khẩu hiện tại người dùng nhập.
  final String currentPassword;

  /// Mật khẩu mới người dùng muốn đổi (8-72 ký tự).
  final String newPassword;

  /// Mật khẩu xác nhận lại.
  final String confirmPassword;

  /// Trạng thái gửi yêu cầu đổi mật khẩu.
  final ChangePasswordStatus status;

  /// Thông báo lỗi hoặc thông báo thành công từ máy chủ.
  final String? message;

  bool get isSubmitting => status == ChangePasswordStatus.submitting;

  ChangePasswordState copyWith({
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    ChangePasswordStatus? status,
    String? message,
    bool clearMessage = false,
  }) {
    return ChangePasswordState(
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      status: status ?? this.status,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [
    currentPassword,
    newPassword,
    confirmPassword,
    status,
    message,
  ];
}
