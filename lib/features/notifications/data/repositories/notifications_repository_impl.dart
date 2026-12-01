import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../mappers/notifications_mapper.dart';

/// Triển khai [NotificationsRepository] qua `/notifications/*`.
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<NotificationPage>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.notifications,
        query: {'page': page, 'limit': limit, if (unreadOnly) 'unread': 'true'},
        cancellation: cancellation,
      );
      final map = requireMap(body);
      final items = requireDataList(body).map(NotificationsMapper.item).toList(growable: false);
      final info = PageInfo.fromJson(map.obj('pagination'), fallbackCount: items.length);
      return NotificationPage(items: items, unreadCount: map.intOr('unread'), page: info.page, hasMore: info.hasMore);
    });
  }

  @override
  Future<Result<void>> markRead(String id) {
    return guardResult(() async {
      final body = await _client.patch(ApiEndpoints.notificationRead(id));
      requireMap(body);
    });
  }

  @override
  Future<Result<void>> markAllRead() {
    return guardResult(() async {
      final body = await _client.patch(ApiEndpoints.notificationsReadAll);
      requireMap(body);
    });
  }
}
