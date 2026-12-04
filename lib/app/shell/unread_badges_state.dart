part of 'unread_badges_bloc.dart';

final class UnreadBadgesState extends Equatable {
  const UnreadBadgesState({
    this.notificationsUnread = 0,
    this.chatUnread = 0,
    this.notificationsLoaded = false,
    this.chatLoaded = false,
  });

  final int notificationsUnread;
  final int chatUnread;
  final bool notificationsLoaded;
  final bool chatLoaded;

  UnreadBadgesState copyWith({int? notificationsUnread, int? chatUnread, bool? notificationsLoaded, bool? chatLoaded}) {
    return UnreadBadgesState(
      notificationsUnread: notificationsUnread ?? this.notificationsUnread,
      chatUnread: chatUnread ?? this.chatUnread,
      notificationsLoaded: notificationsLoaded ?? this.notificationsLoaded,
      chatLoaded: chatLoaded ?? this.chatLoaded,
    );
  }

  @override
  List<Object?> get props => [notificationsUnread, chatUnread, notificationsLoaded, chatLoaded];
}
