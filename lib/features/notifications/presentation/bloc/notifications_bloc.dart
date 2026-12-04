import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/usecases/notifications_usecases.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Quản lý danh sách thông báo phân trang, lọc chưa đọc và đánh dấu đã đọc (server-confirmed).
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc({
    required GetNotifications getNotifications,
    required MarkNotificationRead markRead,
    required MarkAllNotificationsRead markAllRead,
  }) : _getNotifications = getNotifications,
       _markRead = markRead,
       _markAllRead = markAllRead,
       super(const NotificationsState()) {
    on<NotificationsStarted>(_onLoad, transformer: restartable());
    on<NotificationsRefreshed>(_onLoad, transformer: restartable());
    on<NotificationsFilterChanged>(_onFilterChanged, transformer: restartable());
    on<NotificationsMoreRequested>(_onLoadMore, transformer: droppable());
    on<NotificationMarkedRead>(_onMarkRead, transformer: sequential());
    on<NotificationsAllMarkedRead>(_onMarkAllRead, transformer: droppable());
  }

  final GetNotifications _getNotifications;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAllRead;
  Cancellation? _cancellation;
  Cancellation? _loadMoreCancellation;
  int _generation = 0;

  Future<void> _onLoad(NotificationsEvent event, Emitter<NotificationsState> emit) =>
      _fetchFirstPage(unreadOnly: state.unreadOnly, emit: emit, keepCurrentOnError: state.items.isNotEmpty);

  Future<void> _onFilterChanged(NotificationsFilterChanged event, Emitter<NotificationsState> emit) async {
    if (event.unreadOnly == state.unreadOnly && state.status != LoadStatus.initial) return;
    emit(state.copyWith(unreadOnly: event.unreadOnly, items: const [], hasMore: false, page: 1, loadingMore: false));
    await _fetchFirstPage(unreadOnly: event.unreadOnly, emit: emit, keepCurrentOnError: false);
  }

  Future<void> _fetchFirstPage({
    required bool unreadOnly,
    required Emitter<NotificationsState> emit,
    required bool keepCurrentOnError,
  }) async {
    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    _loadMoreCancellation = null;
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;

    emit(
      state.copyWith(
        status: keepCurrentOnError ? LoadStatus.refreshing : LoadStatus.loading,
        unreadOnly: unreadOnly,
        loadingMore: false,
        clearFailure: true,
        clearActionFailure: true,
      ),
    );

    final result = await _getNotifications(unreadOnly: unreadOnly, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: keepCurrentOnError ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (page) {
        final deduped = _deduplicate(const [], page.items);
        emit(
          state.copyWith(
            status: deduped.isEmpty ? LoadStatus.empty : LoadStatus.success,
            items: deduped,
            unreadCount: page.unreadCount,
            page: page.page,
            hasMore: page.hasMore,
            loadingMore: false,
            lastUpdated: DateTime.now(),
            clearFailure: true,
          ),
        );
      },
    );
  }

  Future<void> _onLoadMore(NotificationsMoreRequested event, Emitter<NotificationsState> emit) async {
    // NOTE: Chỉ tải thêm khi danh sách ở trạng thái `success` ổn định — chặn tuyệt đối khi đang `refreshing`.
    if (!state.hasMore || state.loadingMore || state.status != LoadStatus.success) return;
    _loadMoreCancellation?.cancel();
    final cancellation = _loadMoreCancellation = Cancellation();
    final generation = _generation;
    final unreadOnly = state.unreadOnly;
    final nextPage = state.page + 1;
    emit(state.copyWith(loadingMore: true, clearFailure: true));
    final result = await _getNotifications(page: nextPage, unreadOnly: unreadOnly, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: failure is CancelledFailure ? null : failure)),
      (page) {
        emit(
          state.copyWith(
            items: _deduplicate(state.items, page.items),
            unreadCount: page.unreadCount,
            page: page.page,
            hasMore: page.hasMore,
            loadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onMarkRead(NotificationMarkedRead event, Emitter<NotificationsState> emit) async {
    final target = event.notification;
    final current = state.items.where((item) => item.id == target.id).firstOrNull;
    if ((current?.isRead ?? target.isRead) || state.markingIds.contains(target.id)) return;

    final generation = _generation;
    // SECURITY/UX: Không optimistic update — giữ nguyên `isRead = false` cho đến khi server xác nhận.
    emit(state.copyWith(markingIds: {...state.markingIds, target.id}, clearActionFailure: true));
    final result = await _markRead(target.id);
    if (emit.isDone) return;
    final nextMarking = Set<String>.from(state.markingIds)..remove(target.id);
    if (generation != _generation) {
      emit(state.copyWith(markingIds: nextMarking));
      return;
    }

    result.fold(
      (failure) {
        final allowOfflinePreview = failure is NetworkFailure || failure is TimeoutFailure;
        emit(
          state.copyWith(
            markingIds: nextMarking,
            actionFailure: failure,
            failedMarkNotification: allowOfflinePreview ? target : null,
            failedMarkSeq: allowOfflinePreview ? state.failedMarkSeq + 1 : state.failedMarkSeq,
          ),
        );
      },
      (_) {
        final updatedNotification = target.copyWith(isRead: true);
        final updatedItems = state.unreadOnly
            ? state.items.where((item) => item.id != target.id).toList(growable: false)
            : state.items.map((item) => item.id == target.id ? updatedNotification : item).toList(growable: false);
        final nextUnread = state.unreadCount > 0 ? state.unreadCount - 1 : 0;
        final nextStatus = state.unreadOnly && updatedItems.isEmpty ? LoadStatus.empty : state.status;
        emit(
          state.copyWith(
            status: nextStatus,
            items: updatedItems,
            unreadCount: nextUnread,
            markingIds: nextMarking,
            openedNotification: updatedNotification,
            openSeq: state.openSeq + 1,
          ),
        );
      },
    );
  }

  Future<void> _onMarkAllRead(NotificationsAllMarkedRead event, Emitter<NotificationsState> emit) async {
    if (state.unreadCount == 0 && state.items.every((n) => n.isRead)) return;
    final generation = _generation;
    emit(state.copyWith(markAllStatus: SubmitStatus.submitting, clearActionFailure: true));
    final result = await _markAllRead();
    if (emit.isDone) return;
    if (generation != _generation) {
      emit(state.copyWith(markAllStatus: SubmitStatus.idle));
      return;
    }
    result.fold((failure) => emit(state.copyWith(markAllStatus: SubmitStatus.failure, actionFailure: failure)), (_) {
      final updatedItems = state.unreadOnly
          ? const <AppNotification>[]
          : state.items.map((item) => item.copyWith(isRead: true)).toList(growable: false);
      final nextStatus = state.unreadOnly ? LoadStatus.empty : state.status;
      emit(
        state.copyWith(status: nextStatus, items: updatedItems, unreadCount: 0, markAllStatus: SubmitStatus.success),
      );
    });
  }

  static List<AppNotification> _deduplicate(List<AppNotification> existing, List<AppNotification> incoming) {
    final seen = <String>{};
    final result = <AppNotification>[];
    for (final item in existing) {
      if (seen.add(item.id)) result.add(item);
    }
    for (final item in incoming) {
      if (seen.add(item.id)) result.add(item);
    }
    return List<AppNotification>.unmodifiable(result);
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    return super.close();
  }
}
