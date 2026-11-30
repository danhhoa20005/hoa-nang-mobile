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
  int _generation = 0;

  Future<void> _onLoad(NotificationsEvent event, Emitter<NotificationsState> emit) =>
      _fetchFirstPage(unreadOnly: state.unreadOnly, emit: emit, keepCurrentOnError: state.items.isNotEmpty);

  Future<void> _onFilterChanged(NotificationsFilterChanged event, Emitter<NotificationsState> emit) async {
    if (event.unreadOnly == state.unreadOnly && state.status != LoadStatus.initial) return;
    emit(state.copyWith(unreadOnly: event.unreadOnly, items: const [], hasMore: false, page: 1));
    await _fetchFirstPage(unreadOnly: event.unreadOnly, emit: emit, keepCurrentOnError: false);
  }

  Future<void> _fetchFirstPage({
    required bool unreadOnly,
    required Emitter<NotificationsState> emit,
    required bool keepCurrentOnError,
  }) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;

    emit(
      state.copyWith(
        status: keepCurrentOnError ? LoadStatus.refreshing : LoadStatus.loading,
        unreadOnly: unreadOnly,
        clearFailure: true,
        clearActionFailure: true,
      ),
    );

    final result = await _getNotifications(unreadOnly: unreadOnly, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: keepCurrentOnError ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (page) => emit(
        state.copyWith(
          status: page.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          items: page.items,
          unreadCount: page.unreadCount,
          page: page.page,
          hasMore: page.hasMore,
          loadingMore: false,
          lastUpdated: DateTime.now(),
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(NotificationsMoreRequested event, Emitter<NotificationsState> emit) async {
    if (!state.hasMore || state.loadingMore || !state.status.hasContent) return;
    final generation = _generation;
    final unreadOnly = state.unreadOnly;
    emit(state.copyWith(loadingMore: true, clearFailure: true));
    final result = await _getNotifications(page: state.page + 1, unreadOnly: unreadOnly, cancellation: _cancellation);
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: failure is CancelledFailure ? null : failure)),
      (page) {
        final known = state.items.map((n) => n.id).toSet();
        emit(
          state.copyWith(
            items: [...state.items, ...page.items.where((n) => !known.contains(n.id))],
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

    // SECURITY/UX: Không optimistic update — giữ nguyên `isRead = false` cho đến khi server xác nhận.
    emit(state.copyWith(markingIds: {...state.markingIds, target.id}, clearActionFailure: true));
    final result = await _markRead(target.id);
    final nextMarking = Set<String>.from(state.markingIds)..remove(target.id);

    result.fold((failure) => emit(state.copyWith(markingIds: nextMarking, actionFailure: failure)), (_) {
      final updatedNotification = target.copyWith(isRead: true);
      final updatedItems = state.items
          .map((item) => item.id == target.id ? updatedNotification : item)
          .toList(growable: false);
      final nextUnread = state.unreadCount > 0 ? state.unreadCount - 1 : 0;
      emit(
        state.copyWith(
          items: updatedItems,
          unreadCount: nextUnread,
          markingIds: nextMarking,
          openedNotification: updatedNotification,
          openSeq: state.openSeq + 1,
        ),
      );
    });
  }

  Future<void> _onMarkAllRead(NotificationsAllMarkedRead event, Emitter<NotificationsState> emit) async {
    if (state.unreadCount == 0 && state.items.every((n) => n.isRead)) return;
    emit(state.copyWith(markAllStatus: SubmitStatus.submitting, clearActionFailure: true));
    final result = await _markAllRead();
    result.fold((failure) => emit(state.copyWith(markAllStatus: SubmitStatus.failure, actionFailure: failure)), (_) {
      final updatedItems = state.items.map((item) => item.copyWith(isRead: true)).toList(growable: false);
      emit(state.copyWith(items: updatedItems, unreadCount: 0, markAllStatus: SubmitStatus.success));
    });
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
