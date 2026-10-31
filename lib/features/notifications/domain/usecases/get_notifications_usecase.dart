import 'package:equatable/equatable.dart';
import '../entities/app_notification.dart';
import '../repositories/notification_repository.dart';

/// Tham số truy vấn danh sách thông báo [GetNotificationsUseCase].
class GetNotificationsParams extends Equatable {
  const GetNotificationsParams({
    this.page = 1,
    this.limit = 15,
    this.unreadOnly = false,
  });

  final int page;
  final int limit;
  final bool unreadOnly;

  @override
  List<Object?> get props => [page, limit, unreadOnly];
}

/// Tác vụ nghiệp vụ: Tải danh sách thông báo cá nhân qua `GET /api/notifications`.
class GetNotificationsUseCase {
  const GetNotificationsUseCase(this._repository);

  final NotificationRepository _repository;

  Future<NotificationPageResult> call([
    GetNotificationsParams params = const GetNotificationsParams(),
  ]) {
    return _repository.getNotifications(
      page: params.page,
      limit: params.limit,
      unreadOnly: params.unreadOnly,
    );
  }
}
