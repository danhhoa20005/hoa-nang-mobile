import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'internal_notices_event.dart';
part 'internal_notices_state.dart';

/// BLoC thông báo nội bộ nhân sự (`GET /hr/internal/my-announcements`).
class InternalNoticesBloc extends Bloc<InternalNoticesEvent, InternalNoticesState> {
  InternalNoticesBloc(this._getNotices, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const InternalNoticesState()) {
    on<InternalNoticesLoaded>(_onLoad, transformer: restartable());
    on<InternalNoticesRefreshed>(_onRefresh, transformer: restartable());
    on<InternalNoticesLoadMore>(_onLoadMore, transformer: droppable());
  }

  final GetMyInternalNotices _getNotices;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  Cancellation? _loadMoreCancellation;
  int _generation = 0;

  Future<void> _onLoad(InternalNoticesLoaded event, Emitter<InternalNoticesState> emit) {
    return _fetchFirstPage(isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(InternalNoticesRefreshed event, Emitter<InternalNoticesState> emit) {
    return _fetchFirstPage(isRefresh: true, emit: emit);
  }

  Future<void> _fetchFirstPage({required bool isRefresh, required Emitter<InternalNoticesState> emit}) async {
    _activeCancellation?.cancel();
    _loadMoreCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;

    final hasContent = state.items.isNotEmpty;
    emit(
      state.copyWith(
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        loadingMore: false,
        clearFailure: true,
      ),
    );

    final result = await _getNotices(page: 1, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
      },
      (pageData) {
        emit(
          state.copyWith(
            status: pageData.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            items: pageData.items,
            page: pageData.page,
            hasMore: pageData.hasMore,
            loadingMore: false,
            clearFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<void> _onLoadMore(InternalNoticesLoadMore event, Emitter<InternalNoticesState> emit) async {
    if (!state.hasMore || state.loadingMore || state.status != LoadStatus.success) return;
    final generation = _generation;
    _loadMoreCancellation?.cancel();
    final cancellation = _loadMoreCancellation = Cancellation();
    emit(state.copyWith(loadingMore: true, clearFailure: true));
    final result = await _getNotices(page: state.page + 1, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(loadingMore: false, failure: failure));
      },
      (pageData) {
        final seen = {for (final item in state.items) item.id};
        emit(
          state.copyWith(
            items: [...state.items, ...pageData.items.where((item) => seen.add(item.id))],
            page: pageData.page,
            hasMore: pageData.hasMore,
            loadingMore: false,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    _loadMoreCancellation?.cancel();
    return super.close();
  }
}
