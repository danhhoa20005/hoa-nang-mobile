import 'package:equatable/equatable.dart';
import '../../features/auth/domain/entities/user.dart';

/// Tập hợp toàn bộ sự kiện quản lý phiên đăng nhập cấp ứng dụng ([SessionBloc]).
///
/// Đây là nguồn sự thật duy nhất điều khiển việc chuyển đổi giữa màn hình
/// Khởi động, Đăng nhập, Trang chủ Phụ huynh, Trang chủ Giáo viên và Màn hình chặn vai trò.
sealed class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện phát ra ngay khi ứng dụng khởi động tại `bootstrap` hoặc khi người dùng
/// nhấn "Thử lại" lúc kiểm tra phiên gặp lỗi mạng.
///
/// - **Kết quả**: Gọi `GetCurrentUserUseCase` (`GET /api/auth/me`) để xác minh
///   token đang lưu và cập nhật [SessionState].
final class SessionRestoreRequested extends SessionEvent {
  const SessionRestoreRequested();
}

/// Sự kiện phát ra từ `LoginForm` sau khi `LoginBloc` xác thực thành công.
///
/// - **Dữ liệu**: [user] là thực thể người dùng trả về từ `POST /api/auth/login`.
/// - **Kết quả**: Chuyển [SessionState] sang trạng thái đã xác thực (`authenticated`).
final class SessionUserAuthenticated extends SessionEvent {
  const SessionUserAuthenticated(this.user);

  /// Thông tin người dùng vừa đăng nhập thành công.
  final User user;

  @override
  List<Object?> get props => [user];
}

/// Sự kiện phát ra khi người dùng nhấn nút "Đăng xuất" trên `ProfileForm`
/// hoặc sau khi đổi mật khẩu thành công trên `ChangePasswordForm`.
///
/// - **Dữ liệu**: [reason] là thông báo tùy chọn hiển thị sau khi về trang đăng nhập.
/// - **Kết quả**: Gọi `LogoutUseCase` xóa token bảo mật và đặt lại trạng thái về `unauthenticated`.
final class SessionLogoutRequested extends SessionEvent {
  const SessionLogoutRequested({this.reason});

  /// Thông điệp thông báo lý do đăng xuất (nếu có).
  final String? reason;

  @override
  List<Object?> get props => [reason];
}

/// Sự kiện phát ra tự động từ `AuthInterceptor` khi bất kỳ API nào trả về `401 Unauthorized`.
///
/// - **Kết quả**: Xóa phiên hiện tại và đưa người dùng về màn hình đăng nhập kèm cảnh báo hết phiên.
final class SessionExpiredDetected extends SessionEvent {
  const SessionExpiredDetected();
}
