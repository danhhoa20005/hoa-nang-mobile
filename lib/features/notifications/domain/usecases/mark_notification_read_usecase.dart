import '../entities/app_notification.dart';
import '../repositories/notification_repository.dart';

/// Tác vụ nghiệp vụ: Đánh dấu một thông báo là đã đọc
/// qua `PATCH /api/notifications/:id/read`.
class MarkNotificationReadUseCase {
  const MarkNotificationReadUseCase(this._repository);

  final NotificationRepository _repository;

  Future<AppNotification> call(String notificationId) {
    return _repository.markRead(notificationId);
  }
}
