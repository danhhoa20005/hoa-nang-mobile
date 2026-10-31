import 'package:equatable/equatable.dart';
import '../../features/auth/domain/entities/user.dart';

/// Phân loại trạng thái phiên làm việc cấp toàn ứng dụng.
enum SessionStatus {
  /// Đang kiểm tra token và gọi `GET /api/auth/me` lúc mở ứng dụng.
  checking,

  /// Đã xác thực thành công và có thông tin [User] từ máy chủ.
  authenticated,

  /// Chưa đăng nhập, đã đăng xuất hoặc phiên đã hết hạn.
  unauthenticated,

  /// Có token trên máy nhưng không thể gọi `/api/auth/me` do mất mạng/lỗi máy chủ.
  restoreFailed,
}

/// Trạng thái bất biến của [SessionBloc].
final class SessionState extends Equatable {
  const SessionState({
    this.status = SessionStatus.checking,
    this.user,
    this.message,
  });

  /// Trạng thái kiểm tra/xác thực phiên hiện tại.
  final SessionStatus status;

  /// Thực thể người dùng đã được máy chủ xác minh (chỉ khác `null` khi `authenticated`).
  final User? user;

  /// Thông báo lỗi hoặc lý do kết thúc phiên (ví dụ: hết hạn phiên, đổi mật khẩu xong).
  final String? message;

  SessionState copyWith({
    SessionStatus? status,
    User? user,
    String? message,
    bool clearUser = false,
    bool clearMessage = false,
  }) {
    return SessionState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, user, message];
}
