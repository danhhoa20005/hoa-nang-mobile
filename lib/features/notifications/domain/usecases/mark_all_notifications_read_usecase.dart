import '../repositories/notification_repository.dart';

/// Tác vụ nghiệp vụ: Đánh dấu tất cả thông báo cá nhân là đã đọc
/// qua `PATCH /api/notifications/read-all`.
class MarkAllNotificationsReadUseCase {
  const MarkAllNotificationsReadUseCase(this._repository);

  final NotificationRepository _repository;

  Future<void> call() {
    return _repository.markAllRead();
  }
}
