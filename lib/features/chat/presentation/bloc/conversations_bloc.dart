import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

part 'conversations_event.dart';
part 'conversations_state.dart';

/// Danh sách hội thoại (phân trang) + tìm kiếm phía client.
class ConversationsBloc extends Bloc<ConversationsEvent, ConversationsState> {
  ConversationsBloc(this._getConversations) : super(const ConversationsState()) {
    on<ConversationsLoadEvent>(_load, transformer: restartable());
    on<ConversationsMoreRequested>(_loadMore, transformer: droppable());
    on<ConversationsSearchChanged>(_onSearch);
  }

  final GetConversations _getConversations;
  Cancellation? _cancellation;
  Cancellation? _loadMoreCancellation;

  /// Tăng mỗi lần tải lại để bỏ kết quả "tải thêm" thuộc danh sách cũ.
  int _generation = 0;

  Future<void> _load(ConversationsLoadEvent event, Emitter<ConversationsState> emit) async {
    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final hasData = state.items.isNotEmpty;
    emit(
      state.copyWith(
        status: hasData ? LoadStatus.refreshing : LoadStatus.loading,
        loadingMore: false,
        clearFailure: true,
      ),
    );
    final result = await _getConversations(cancellation: cancellation);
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
    final result = await _getConversations(page: state.page + 1, cancellation: cancellation);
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

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    return super.close();
  }
}
