import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/notification_item.dart';

/// Truy cập `/notifications/*`.
abstract interface class NotificationsRepository {
  Future<Result<NotificationPage>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
    Cancellation? cancellation,
  });

  Future<Result<void>> markRead(String id);

  Future<Result<void>> markAllRead();
}
