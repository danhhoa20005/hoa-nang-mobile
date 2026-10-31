import '../entities/app_notification.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Thông báo cá nhân (`notifications`).
abstract interface class NotificationRepository {
  /// Lấy danh sách thông báo theo trang (`GET /api/notifications`).
  Future<NotificationPageResult> getNotifications({
    int page = 1,
    int limit = 15,
    bool unreadOnly = false,
  });

  /// Đánh dấu một thông báo là đã đọc (`PATCH /api/notifications/:id/read`).
  Future<AppNotification> markRead(String notificationId);

  /// Đánh dấu toàn bộ thông báo của tài khoản là đã đọc (`PATCH /api/notifications/read-all`).
  Future<void> markAllRead();
}
