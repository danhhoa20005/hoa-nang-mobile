import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/paginated_result.dart';
import '../../domain/entities/app_notification.dart';
import '../models/app_notification_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Thông báo (`notifications`).
abstract interface class NotificationRemoteDataSource {
  Future<NotificationPageResult> getNotifications({
    int page = 1,
    int limit = 15,
    bool unreadOnly = false,
  });

  Future<AppNotificationModel> markRead(String notificationId);

  Future<void> markAllRead();
}

/// Triển khai [NotificationRemoteDataSource] sử dụng [ApiClient].
class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  const NotificationRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<NotificationPageResult> getNotifications({
    int page = 1,
    int limit = 15,
    bool unreadOnly = false,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.notifications,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (unreadOnly) 'unread': 'true',
      },
    );

    if (response is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi danh sách thông báo không hợp lệ.',
      );
    }

    final rawList = response['data'];
    final items = <AppNotification>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          items.add(AppNotificationModel.fromJson(item).toEntity());
        }
      }
    }

    final pagination = response['pagination'] is Map<String, dynamic>
        ? response['pagination'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final unreadCount = (response['unread'] as num?)?.toInt() ?? 0;

    return NotificationPageResult(
      paginated: PaginatedResult<AppNotification>(
        items: items,
        page: (pagination['page'] as num?)?.toInt() ?? page,
        limit: (pagination['limit'] as num?)?.toInt() ?? limit,
        total: (pagination['total'] as num?)?.toInt() ?? items.length,
        totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
      ),
      unreadCount: unreadCount,
    );
  }

  @override
  Future<AppNotificationModel> markRead(String notificationId) async {
    final response = await _apiClient.patch(
      ApiEndpoints.markNotificationRead(notificationId),
    );
    if (response is! Map<String, dynamic> ||
        response['data'] is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi đánh dấu thông báo đã đọc không hợp lệ.',
      );
    }
    return AppNotificationModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<void> markAllRead() async {
    await _apiClient.patch(ApiEndpoints.markAllNotificationsRead);
  }
}
