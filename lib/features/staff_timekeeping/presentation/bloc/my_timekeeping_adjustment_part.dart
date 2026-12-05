part of 'my_timekeeping_bloc.dart';

/// Phần xử lý vòng đời đơn điều chỉnh / bù công (`/timekeeping/adjustments*`) của [MyTimekeepingBloc].
extension _MyTimekeepingAdjustmentHandlers on MyTimekeepingBloc {
  List<AttendanceAdjustmentItem> _resolveAdjustments(
    Result<List<AttendanceAdjustmentItem>>? adjResult, {
    required List<AttendanceAdjustmentItem> fallback,
  }) {
    if (adjResult == null) return fallback;
    return adjResult.fold((_) => fallback, (items) => items);
  }

  Future<void> _onSaveDraft(TimekeepingAdjustmentDraftSaved event, Emitter<MyTimekeepingState> emit) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    if (event.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'REASON_REQUIRED'),
        ),
      );
      return;
    }
    final res = await repo.createAdjustmentDraft(
      workDate: event.workDate,
      adjustmentType: event.adjustmentType,
      requestedTime: event.requestedTime,
      requestedDayOffset: event.requestedDayOffset,
      reason: event.reason,
    );
    if (emit.isDone) return;
    await res.fold((f) => _handleMutationFailure(f, emit), (item) => _reloadAfterAdjustment(item, emit));
  }

  Future<void> _onUpdateAdjustment(TimekeepingAdjustmentUpdated event, Emitter<MyTimekeepingState> emit) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    if (event.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'REASON_REQUIRED'),
        ),
      );
      return;
    }
    final res = await repo.updateAdjustment(
      event.id,
      version: event.version,
      workDate: event.workDate,
      adjustmentType: event.adjustmentType,
      requestedTime: event.requestedTime,
      requestedDayOffset: event.requestedDayOffset,
      reason: event.reason,
    );
    if (emit.isDone) return;
    await res.fold((f) => _handleMutationFailure(f, emit), (item) => _reloadAfterAdjustment(item, emit));
  }

  Future<void> _onSubmitAdjustment(TimekeepingAdjustmentSubmitted event, Emitter<MyTimekeepingState> emit) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await repo.submitAdjustment(event.id, version: event.version);
    if (emit.isDone) return;
    await res.fold((f) => _handleMutationFailure(f, emit), (item) => _reloadAfterAdjustment(item, emit));
  }

  Future<void> _onCancelAdjustment(TimekeepingAdjustmentCancelled event, Emitter<MyTimekeepingState> emit) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await repo.cancelAdjustment(event.id, version: event.version, cancelReason: event.cancelReason);
    if (emit.isDone) return;
    await res.fold((f) => _handleMutationFailure(f, emit), (item) => _reloadAfterAdjustment(item, emit));
  }

  Future<void> _handleMutationFailure(Failure failure, Emitter<MyTimekeepingState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure));
    if (failure is ConflictFailure) {
      await _reloadStateFromServer(emit, markSubmitSuccess: false);
    }
  }

  Future<void> _reloadAfterAdjustment(AttendanceAdjustmentItem updatedItem, Emitter<MyTimekeepingState> emit) async {
    await _reloadStateFromServer(emit, markSubmitSuccess: true, fallbackAdjustment: updatedItem);
  }

  Future<void> _reloadAfterCorrection(TimekeepingCorrection created, Emitter<MyTimekeepingState> emit) async {
    await _reloadStateFromServer(emit, markSubmitSuccess: true, fallbackCorrection: created);
  }

  Future<void> _reloadStateFromServer(
    Emitter<MyTimekeepingState> emit, {
    required bool markSubmitSuccess,
    TimekeepingCorrection? fallbackCorrection,
    AttendanceAdjustmentItem? fallbackAdjustment,
  }) async {
    _activeCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;

    final tkFuture = _getMyTimekeeping(cancellation: cancellation);
    final adjFuture = _repository?.getAdjustments(cancellation: cancellation);
    final reloaded = await tkFuture;
    final adjReloaded = adjFuture == null ? null : await adjFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    final fallbackAdjList = _upsertFallbackAdjustment(state.adjustments, fallbackAdjustment);
    final freshAdjustments = _resolveAdjustments(adjReloaded, fallback: fallbackAdjList);

    reloaded.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        final nextData = fallbackCorrection == null
            ? state.data
            : MyTimekeepingData(
                records: state.data.records,
                corrections: [fallbackCorrection, ...state.data.corrections],
              );
        emit(
          state.copyWith(
            status: LoadStatus.success,
            data: nextData,
            adjustments: freshAdjustments,
            submitStatus: markSubmitSuccess ? SubmitStatus.success : state.submitStatus,
            clearSubmitFailure: markSubmitSuccess,
            lastUpdated: _clock(),
          ),
        );
      },
      (fresh) {
        final isEmpty = fresh.isEmpty && freshAdjustments.isEmpty;
        emit(
          state.copyWith(
            status: isEmpty ? LoadStatus.empty : LoadStatus.success,
            data: fresh,
            adjustments: freshAdjustments,
            submitStatus: markSubmitSuccess ? SubmitStatus.success : state.submitStatus,
            clearSubmitFailure: markSubmitSuccess,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  List<AttendanceAdjustmentItem> _upsertFallbackAdjustment(
    List<AttendanceAdjustmentItem> current,
    AttendanceAdjustmentItem? item,
  ) {
    if (item == null) return current;
    final idx = current.indexWhere((e) => e.id == item.id);
    if (idx < 0) return [item, ...current];
    final copy = [...current];
    copy[idx] = item;
    return List<AttendanceAdjustmentItem>.unmodifiable(copy);
  }
}
