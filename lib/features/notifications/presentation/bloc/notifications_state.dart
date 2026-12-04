part of 'notifications_bloc.dart';

final class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.unreadCount = 0,
    this.unreadOnly = false,
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.markingIds = const {},
    this.markAllStatus = SubmitStatus.idle,
    this.failure,
    this.actionFailure,
    this.lastUpdated,
    this.openedNotification,
    this.openSeq = 0,
    this.failedMarkNotification,
    this.failedMarkSeq = 0,
  });

  final LoadStatus status;
  final List<AppNotification> items;
  final int unreadCount;
  final bool unreadOnly;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Các thông báo đang gọi `PATCH /:id/read` (chưa đổi `isRead` tới khi server OK).
  final Set<String> markingIds;
  final SubmitStatus markAllStatus;
  final Failure? failure;
  final Failure? actionFailure;
  final DateTime? lastUpdated;

  /// Thông báo vừa được server xác nhận đã đọc → UI mở đích điều hướng hoặc chi tiết.
  final AppNotification? openedNotification;
  final int openSeq;

  /// Thông báo đánh dấu đọc thất bại do mạng/timeout → UI mở chi tiết cục bộ mà không đánh dấu đã đọc.
  final AppNotification? failedMarkNotification;
  final int failedMarkSeq;

  NotificationsState copyWith({
    LoadStatus? status,
    List<AppNotification>? items,
    int? unreadCount,
    bool? unreadOnly,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Set<String>? markingIds,
    SubmitStatus? markAllStatus,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    DateTime? lastUpdated,
    AppNotification? openedNotification,
    int? openSeq,
    AppNotification? failedMarkNotification,
    int? failedMarkSeq,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      unreadCount: unreadCount ?? this.unreadCount,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      markingIds: markingIds ?? this.markingIds,
      markAllStatus: markAllStatus ?? this.markAllStatus,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      openedNotification: openedNotification ?? this.openedNotification,
      openSeq: openSeq ?? this.openSeq,
      failedMarkNotification: failedMarkNotification ?? this.failedMarkNotification,
      failedMarkSeq: failedMarkSeq ?? this.failedMarkSeq,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    unreadCount,
    unreadOnly,
    page,
    hasMore,
    loadingMore,
    markingIds,
    markAllStatus,
    failure,
    actionFailure,
    lastUpdated,
    openedNotification,
    openSeq,
    failedMarkNotification,
    failedMarkSeq,
  ];
}
