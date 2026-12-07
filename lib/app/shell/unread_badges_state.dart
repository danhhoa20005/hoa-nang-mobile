part of 'unread_badges_bloc.dart';

final class UnreadBadgesState extends Equatable {
  const UnreadBadgesState({
    this.notificationsUnread = 0,
    this.chatUnread = 0,
    this.notificationsLoaded = false,
    this.chatLoaded = false,
    this.chatChangeTick = 0,
  });

  final int notificationsUnread;
  final int chatUnread;
  final bool notificationsLoaded;
  final bool chatLoaded;

  /// Tăng mỗi khi phát hiện thay đổi danh sách hội thoại chưa đọc từ máy chủ,
  /// giúp `ConversationsPage` tự làm mới tức thì mà không cần kéo tay.
  final int chatChangeTick;

  UnreadBadgesState copyWith({
    int? notificationsUnread,
    int? chatUnread,
    bool? notificationsLoaded,
    bool? chatLoaded,
    int? chatChangeTick,
  }) {
    return UnreadBadgesState(
      notificationsUnread: notificationsUnread ?? this.notificationsUnread,
      chatUnread: chatUnread ?? this.chatUnread,
      notificationsLoaded: notificationsLoaded ?? this.notificationsLoaded,
      chatLoaded: chatLoaded ?? this.chatLoaded,
      chatChangeTick: chatChangeTick ?? this.chatChangeTick,
    );
  }

  @override
  List<Object?> get props => [notificationsUnread, chatUnread, notificationsLoaded, chatLoaded, chatChangeTick];
}
