import 'package:equatable/equatable.dart';

/// Thông báo của người dùng từ `/notifications`.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.type = 'info',
    this.link = '',
    this.isRead = false,
    this.createdAt,
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final String link;
  final bool isRead;
  final DateTime? createdAt;

  /// Tập khóa siêu dữ liệu đã lọc an toàn (chỉ chuỗi ID) để hỗ trợ điều hướng nội bộ.
  final Map<String, String> metadata;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    message: message,
    type: type,
    link: link,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt,
    metadata: metadata,
  );

  @override
  List<Object?> get props => [id, title, message, type, link, isRead, createdAt, metadata];
}

/// Một trang danh sách thông báo kèm tổng số thông báo chưa đọc toàn tài khoản.
class NotificationPage extends Equatable {
  const NotificationPage({required this.items, required this.unreadCount, required this.page, required this.hasMore});

  final List<AppNotification> items;
  final int unreadCount;
  final int page;
  final bool hasMore;

  @override
  List<Object?> get props => [items, unreadCount, page, hasMore];
}
