part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

final class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted();
}

final class NotificationsRefreshed extends NotificationsEvent {
  const NotificationsRefreshed();
}

final class NotificationsFilterChanged extends NotificationsEvent {
  const NotificationsFilterChanged({required this.unreadOnly});

  final bool unreadOnly;

  @override
  List<Object?> get props => [unreadOnly];
}

final class NotificationsMoreRequested extends NotificationsEvent {
  const NotificationsMoreRequested();
}

/// Chạm một thông báo chưa đọc: chỉ đánh dấu đọc trên UI SAU khi server trả thành công.
final class NotificationMarkedRead extends NotificationsEvent {
  const NotificationMarkedRead(this.notification);

  final AppNotification notification;

  @override
  List<Object?> get props => [notification];
}

final class NotificationsAllMarkedRead extends NotificationsEvent {
  const NotificationsAllMarkedRead();
}
