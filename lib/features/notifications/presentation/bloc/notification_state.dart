import 'package:equatable/equatable.dart';
import '../../domain/entities/app_notification.dart';

/// Trạng thái tải danh sách thông báo cá nhân.
enum NotificationStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của `NotificationBloc`.
final class NotificationState extends Equatable {
  const NotificationState({
    this.status = NotificationStatus.initial,
    this.notifications = const [],
    this.unreadCount = 0,
    this.unreadOnly = false,
    this.isMarkingAll = false,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách thông báo.
  final NotificationStatus status;

  /// Danh sách thông báo hiện tại.
  final List<AppNotification> notifications;

  /// Số lượng thông báo chưa đọc từ máy chủ.
  final int unreadCount;

  /// Cờ lọc chỉ hiển thị thông báo chưa đọc.
  final bool unreadOnly;

  /// Cờ đang thực thi đánh dấu tất cả là đã đọc.
  final bool isMarkingAll;

  /// Thông báo lỗi tiếng Việt (nếu có).
  final String? errorMessage;

  NotificationState copyWith({
    NotificationStatus? status,
    List<AppNotification>? notifications,
    int? unreadCount,
    bool? unreadOnly,
    bool? isMarkingAll,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      isMarkingAll: isMarkingAll ?? this.isMarkingAll,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    notifications,
    unreadCount,
    unreadOnly,
    isMarkingAll,
    errorMessage,
  ];
}
