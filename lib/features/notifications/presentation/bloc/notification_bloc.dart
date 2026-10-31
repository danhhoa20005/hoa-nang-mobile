import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/usecases/mark_all_notifications_read_usecase.dart';
import '../../domain/usecases/mark_notification_read_usecase.dart';
import 'notification_event.dart';
import 'notification_state.dart';

/// Bloc quản lý danh sách thông báo cá nhân và thao tác đánh dấu đã đọc.
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc({
    required this._getNotificationsUseCase,
    required this._markNotificationReadUseCase,
    required this._markAllNotificationsReadUseCase,
  }) : super(const NotificationState()) {
    on<NotificationsRequested>(_onNotificationsRequested);
    on<NotificationMarkedRead>(_onNotificationMarkedRead);
    on<AllNotificationsMarkedRead>(_onAllNotificationsMarkedRead);
  }

  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationReadUseCase _markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase _markAllNotificationsReadUseCase;
  int _requestGeneration = 0;

  /// Tải danh sách thông báo cá nhân theo bộ lọc hiện tại.
  Future<void> _onNotificationsRequested(
    NotificationsRequested event,
    Emitter<NotificationState> emit,
  ) async {
    final currentGen = ++_requestGeneration;
    final nextUnreadOnly = event.unreadOnly ?? state.unreadOnly;

    emit(
      state.copyWith(
        status: NotificationStatus.loading,
        unreadOnly: nextUnreadOnly,
        clearError: true,
      ),
    );

    try {
      final result = await _getNotificationsUseCase(
        GetNotificationsParams(page: 1, limit: 30, unreadOnly: nextUnreadOnly),
      );
      if (emit.isDone || currentGen != _requestGeneration) return;

      final items = result.paginated.items;
      emit(
        state.copyWith(
          status: items.isEmpty
              ? NotificationStatus.empty
              : NotificationStatus.success,
          notifications: items,
          unreadCount: result.unreadCount,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          status: NotificationStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Đánh dấu một thông báo cụ thể là đã đọc.
  Future<void> _onNotificationMarkedRead(
    NotificationMarkedRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _markNotificationReadUseCase(event.notificationId);
      if (emit.isDone) return;

      final updatedList = state.notifications.map((item) {
        if (item.id == event.notificationId) {
          return item.copyWith(isRead: true);
        }
        return item;
      }).toList();

      final nextUnread = state.unreadCount > 0 ? state.unreadCount - 1 : 0;
      emit(state.copyWith(notifications: updatedList, unreadCount: nextUnread));
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(errorMessage: error.userMessage));
    }
  }

  /// Đánh dấu tất cả thông báo cá nhân là đã đọc.
  Future<void> _onAllNotificationsMarkedRead(
    AllNotificationsMarkedRead event,
    Emitter<NotificationState> emit,
  ) async {
    if (state.isMarkingAll || state.unreadCount == 0) return;

    emit(state.copyWith(isMarkingAll: true, clearError: true));
    try {
      await _markAllNotificationsReadUseCase();
      if (emit.isDone) return;

      final updatedList = state.notifications
          .map((item) => item.copyWith(isRead: true))
          .toList();

      emit(
        state.copyWith(
          notifications: updatedList,
          unreadCount: 0,
          isMarkingAll: false,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isMarkingAll: false, errorMessage: error.userMessage),
      );
    }
  }
}
