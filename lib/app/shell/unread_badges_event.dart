part of 'unread_badges_bloc.dart';

sealed class UnreadBadgesEvent extends Equatable {
  const UnreadBadgesEvent();

  @override
  List<Object?> get props => [];
}

/// Làm mới số chưa đọc từ máy chủ theo đúng quyền vai trò và `enabledModules`.
final class UnreadBadgesRefreshed extends UnreadBadgesEvent {
  const UnreadBadgesRefreshed({this.notificationsEnabled, this.chatEnabled});

  final bool? notificationsEnabled;
  final bool? chatEnabled;

  @override
  List<Object?> get props => [notificationsEnabled, chatEnabled];
}

/// Đồng bộ tức thì số thông báo chưa đọc sau khi `NotificationsPage` đánh dấu đã đọc.
final class UnreadNotificationsSynced extends UnreadBadgesEvent {
  const UnreadNotificationsSynced(this.unreadCount);

  final int unreadCount;

  @override
  List<Object?> get props => [unreadCount];
}

/// Đồng bộ tức thì số tin nhắn chưa đọc sau khi đọc/lưu trữ cuộc trò chuyện.
final class UnreadChatSynced extends UnreadBadgesEvent {
  const UnreadChatSynced(this.unreadCount);

  final int unreadCount;

  @override
  List<Object?> get props => [unreadCount];
}
