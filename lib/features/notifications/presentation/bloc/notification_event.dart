import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của `NotificationBloc`.
///
/// Quản lý danh sách thông báo cá nhân, lọc thông báo chưa đọc,
/// đánh dấu từng thông báo hoặc toàn bộ thông báo là đã đọc.
sealed class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện yêu cầu tải danh sách thông báo từ `GET /api/notifications`.
///
/// - **Nguồn kích hoạt**: Khi mở tab Thông báo, đổi bộ lọc `unreadOnly` hoặc kéo làm mới.
/// - **Dữ liệu**: [unreadOnly] (`true` nếu chỉ xem thông báo chưa đọc).
/// - **Kết quả**: Phát `NotificationStatus.success` hoặc `empty` / `failure`.
final class NotificationsRequested extends NotificationEvent {
  const NotificationsRequested({this.unreadOnly});

  final bool? unreadOnly;

  @override
  List<Object?> get props => [unreadOnly];
}

/// Sự kiện phát ra khi người dùng chạm vào một thông báo chưa đọc trên `NotificationListForm`.
///
/// - **Dữ liệu**: [notificationId] là mã `_id` của thông báo.
/// - **Kết quả**: Gọi `MarkNotificationReadUseCase` (`PATCH /api/notifications/:id/read`)
///   và cập nhật trạng thái `isRead = true` kèm giảm `unreadCount`.
final class NotificationMarkedRead extends NotificationEvent {
  const NotificationMarkedRead(this.notificationId);

  final String notificationId;

  @override
  List<Object?> get props => [notificationId];
}

/// Sự kiện phát ra khi người dùng nhấn nút "Đánh dấu tất cả đã đọc".
///
/// - **Kết quả**: Gọi `MarkAllNotificationsReadUseCase` (`PATCH /api/notifications/read-all`)
///   và chuyển toàn bộ thông báo sang `isRead = true`, `unreadCount = 0`.
final class AllNotificationsMarkedRead extends NotificationEvent {
  const AllNotificationsMarkedRead();
}
