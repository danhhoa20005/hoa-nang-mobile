import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/repositories/staff_timekeeping_repository.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'my_timekeeping_adjustment_part.dart';
part 'my_timekeeping_event.dart';
part 'my_timekeeping_state.dart';

/// BLoC chấm công cá nhân (`GET /timekeeping/me`) và vòng đời đơn điều chỉnh (`/timekeeping/adjustments*`).
class MyTimekeepingBloc extends Bloc<MyTimekeepingEvent, MyTimekeepingState> {
  MyTimekeepingBloc({
    required GetMyTimekeeping getMyTimekeeping,
    required SubmitTimekeepingCorrection submitCorrection,
    StaffTimekeepingRepository? repository,
    DateTime Function()? clock,
  }) : _getMyTimekeeping = getMyTimekeeping,
       _submitCorrection = submitCorrection,
       _repository = repository,
       _clock = clock ?? DateTime.now,
       super(const MyTimekeepingState()) {
    on<MyTimekeepingLoaded>(_onLoad, transformer: restartable());
    on<MyTimekeepingRefreshed>(_onRefresh, transformer: restartable());
    on<TimekeepingCorrectionSubmitted>(_onSubmitCorrection, transformer: droppable());
    on<TimekeepingAdjustmentDraftSaved>(_onSaveDraft, transformer: droppable());
    on<TimekeepingAdjustmentUpdated>(_onUpdateAdjustment, transformer: droppable());
    on<TimekeepingAdjustmentSubmitted>(_onSubmitAdjustment, transformer: droppable());
    on<TimekeepingAdjustmentCancelled>(_onCancelAdjustment, transformer: droppable());
  }

  final GetMyTimekeeping _getMyTimekeeping;
  final SubmitTimekeepingCorrection _submitCorrection;
  final StaffTimekeepingRepository? _repository;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  int _generation = 0;

  Future<void> _onLoad(MyTimekeepingLoaded event, Emitter<MyTimekeepingState> emit) {
    return _fetch(isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(MyTimekeepingRefreshed event, Emitter<MyTimekeepingState> emit) {
    return _fetch(isRefresh: true, emit: emit);
  }

  Future<void> _fetch({required bool isRefresh, required Emitter<MyTimekeepingState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;
    final generation = ++_generation;

    final hasContent = !state.data.isEmpty || state.adjustments.isNotEmpty;
    final keepSubmitting = state.submitStatus == SubmitStatus.submitting;
    emit(
      state.copyWith(
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearFailure: true,
        submitStatus: keepSubmitting ? SubmitStatus.submitting : SubmitStatus.idle,
        clearSubmitFailure: !keepSubmitting,
      ),
    );

    final tkFuture = _getMyTimekeeping(cancellation: cancellation);
    final adjFuture = _repository?.getAdjustments(cancellation: cancellation);
    final result = await tkFuture;
    final adjResult = adjFuture == null ? null : await adjFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    final loadedAdjustments = _resolveAdjustments(adjResult, fallback: state.adjustments);

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(state.copyWith(status: LoadStatus.success, adjustments: loadedAdjustments, failure: failure));
        } else {
          emit(state.copyWith(status: LoadStatus.failure, adjustments: loadedAdjustments, failure: failure));
        }
      },
      (data) {
        final isEmpty = data.isEmpty && loadedAdjustments.isEmpty;
        emit(
          state.copyWith(
            status: isEmpty ? LoadStatus.empty : LoadStatus.success,
            data: data,
            adjustments: loadedAdjustments,
            clearFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<void> _onSubmitCorrection(TimekeepingCorrectionSubmitted event, Emitter<MyTimekeepingState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    if (event.input.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'REASON_REQUIRED'),
        ),
      );
      return;
    }

    final result = await _submitCorrection(event.input);
    if (emit.isDone) return;
    await result.fold(
      (failure) => _handleMutationFailure(failure, emit),
      (created) => _reloadAfterCorrection(created, emit),
    );
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
