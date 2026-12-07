import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/chat_usecases.dart';

part 'conversations_event.dart';
part 'conversations_state.dart';

/// Danh sách hội thoại (phân trang), tìm kiếm phía client và lưu trữ hội thoại thật (HN-009).
class ConversationsBloc extends Bloc<ConversationsEvent, ConversationsState> {
  ConversationsBloc(this._getConversations, {ChatRepository? chatRepository})
    : _chatRepository = chatRepository,
      super(const ConversationsState()) {
    on<ConversationsLoadEvent>(_load, transformer: restartable());
    on<ConversationsMoreRequested>(_loadMore, transformer: droppable());
    on<ConversationsSearchChanged>(_onSearch);
    on<ConversationsUnreadOnlyChanged>(_onUnreadOnlyChanged);
    on<ConversationsStudentFilterChanged>(_onStudentFilterChanged);
    on<ConversationsClassFilterChanged>(_onClassFilterChanged);
    on<ConversationArchiveRequested>(_onArchive, transformer: sequential());
  }

  final GetConversations _getConversations;
  final ChatRepository? _chatRepository;
  Cancellation? _cancellation;
  Cancellation? _loadMoreCancellation;

  /// Tăng mỗi lần tải lại để bỏ kết quả "tải thêm" thuộc danh sách cũ.
  int _generation = 0;

  Future<void> _load(ConversationsLoadEvent event, Emitter<ConversationsState> emit) async {
    final targetArchived = event is ConversationsArchiveFilterChanged ? event.showArchived : state.showArchived;
    final switchedMode = targetArchived != state.showArchived;
    if (event is ConversationsArchiveFilterChanged && !switchedMode && state.status != LoadStatus.initial) return;

    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final hasData = !switchedMode && state.items.isNotEmpty;
    emit(
      state.copyWith(
        status: hasData ? LoadStatus.refreshing : LoadStatus.loading,
        showArchived: targetArchived,
        unreadOnly: targetArchived ? false : state.unreadOnly,
        items: switchedMode ? const [] : state.items,
        page: switchedMode ? 1 : state.page,
        hasMore: switchedMode ? false : state.hasMore,
        loadingMore: false,
        clearFailure: true,
      ),
    );
    final result = await _getConversations(archived: targetArchived, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: hasData ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (page) => emit(
        state.copyWith(
          status: page.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          items: page.items,
          page: page.page,
          hasMore: page.hasMore,
          loadingMore: false,
          lastUpdated: DateTime.now(),
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _loadMore(ConversationsMoreRequested event, Emitter<ConversationsState> emit) async {
    if (!state.hasMore || state.loadingMore || state.status != LoadStatus.success) return;
    final generation = _generation;
    _loadMoreCancellation?.cancel();
    final cancellation = _loadMoreCancellation = Cancellation();
    emit(state.copyWith(loadingMore: true, clearFailure: true));
    final result = await _getConversations(
      page: state.page + 1,
      archived: state.showArchived,
      cancellation: cancellation,
    );
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: failure is CancelledFailure ? null : failure)),
      (page) {
        // NOTE: bỏ trùng ID vì danh sách sắp theo tin mới nhất có thể dịch trang.
        final known = state.items.map((c) => c.id).toSet();
        emit(
          state.copyWith(
            items: [...state.items, ...page.items.where((c) => !known.contains(c.id))],
            page: page.page,
            hasMore: page.hasMore,
            loadingMore: false,
          ),
        );
      },
    );
  }

  void _onSearch(ConversationsSearchChanged event, Emitter<ConversationsState> emit) {
    emit(state.copyWith(query: event.query));
  }

  void _onUnreadOnlyChanged(ConversationsUnreadOnlyChanged event, Emitter<ConversationsState> emit) {
    emit(state.copyWith(unreadOnly: event.unreadOnly, showArchived: event.unreadOnly ? false : state.showArchived));
  }

  void _onStudentFilterChanged(ConversationsStudentFilterChanged event, Emitter<ConversationsState> emit) {
    emit(state.copyWith(studentFilter: event.studentFilter, clearStudentFilter: event.studentFilter == null));
  }

  void _onClassFilterChanged(ConversationsClassFilterChanged event, Emitter<ConversationsState> emit) {
    emit(state.copyWith(classFilter: event.classFilter, clearClassFilter: event.classFilter == null));
  }

  Future<void> _onArchive(ConversationArchiveRequested event, Emitter<ConversationsState> emit) async {
    final repo = _chatRepository;
    if (repo == null || state.archivingIds.contains(event.conversationId)) return;
    emit(state.copyWith(archivingIds: {...state.archivingIds, event.conversationId}, clearActionFailure: true));
    final result = await repo.setArchived(event.conversationId, archived: event.archived);
    if (emit.isDone) return;
    final nextArchiving = Set<String>.of(state.archivingIds)..remove(event.conversationId);
    result.fold(
      (failure) =>
          emit(state.copyWith(archivingIds: nextArchiving, actionFailure: failure, actionTick: state.actionTick + 1)),
      (_) {
        final removeFromCurrentView = event.archived != state.showArchived;
        final nextItems = removeFromCurrentView
            ? state.items.where((c) => c.id != event.conversationId).toList(growable: false)
            : state.items;
        emit(
          state.copyWith(
            status: nextItems.isEmpty ? LoadStatus.empty : LoadStatus.success,
            items: nextItems,
            archivingIds: nextArchiving,
            archiveSuccessTick: state.archiveSuccessTick + 1,
            lastArchivedState: event.archived,
            clearActionFailure: true,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    return super.close();
  }
}
