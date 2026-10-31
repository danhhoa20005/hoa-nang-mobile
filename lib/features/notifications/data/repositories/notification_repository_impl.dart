import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';

/// Triển khai [NotificationRepository] kết nối với [NotificationRemoteDataSource].
class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl({required this._remoteDataSource});

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<NotificationPageResult> getNotifications({
    int page = 1,
    int limit = 15,
    bool unreadOnly = false,
  }) {
    return _remoteDataSource.getNotifications(
      page: page,
      limit: limit,
      unreadOnly: unreadOnly,
    );
  }

  @override
  Future<AppNotification> markRead(String notificationId) async {
    final model = await _remoteDataSource.markRead(notificationId);
    return model.toEntity();
  }

  @override
  Future<void> markAllRead() {
    return _remoteDataSource.markAllRead();
  }
}
