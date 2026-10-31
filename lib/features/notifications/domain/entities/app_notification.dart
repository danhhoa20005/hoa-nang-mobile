import 'package:equatable/equatable.dart';
import '../../../../shared/models/paginated_result.dart';

/// Thực thể Thông báo cá nhân trả về từ `GET /api/notifications`.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.link = '',
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String createdAt;
  final String link;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      link: link,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    message,
    type,
    isRead,
    createdAt,
    link,
  ];
}

/// Kết quả trang thông báo kèm tổng số thông báo chưa đọc (`unread`).
class NotificationPageResult extends Equatable {
  const NotificationPageResult({
    required this.paginated,
    required this.unreadCount,
  });

  final PaginatedResult<AppNotification> paginated;
  final int unreadCount;

  @override
  List<Object?> get props => [paginated, unreadCount];
}
