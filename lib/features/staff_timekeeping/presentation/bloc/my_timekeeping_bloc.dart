import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'my_timekeeping_event.dart';
part 'my_timekeeping_state.dart';

/// BLoC chấm công cá nhân (`GET /timekeeping/me`) và gửi phiếu điều chỉnh (`POST /timekeeping/corrections`).
class MyTimekeepingBloc extends Bloc<MyTimekeepingEvent, MyTimekeepingState> {
  MyTimekeepingBloc({
    required GetMyTimekeeping getMyTimekeeping,
    required SubmitTimekeepingCorrection submitCorrection,
    DateTime Function()? clock,
  }) : _getMyTimekeeping = getMyTimekeeping,
       _submitCorrection = submitCorrection,
       _clock = clock ?? DateTime.now,
       super(const MyTimekeepingState()) {
    on<MyTimekeepingLoaded>(_onLoad, transformer: restartable());
    on<MyTimekeepingRefreshed>(_onRefresh, transformer: restartable());
    on<TimekeepingCorrectionSubmitted>(_onSubmitCorrection, transformer: droppable());
  }

  final GetMyTimekeeping _getMyTimekeeping;
  final SubmitTimekeepingCorrection _submitCorrection;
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

    final hasContent = !state.data.isEmpty;
    emit(
      state.copyWith(
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearFailure: true,
        submitStatus: SubmitStatus.idle,
        clearSubmitFailure: true,
      ),
    );

    final result = await _getMyTimekeeping(cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
      },
      (data) {
        emit(
          state.copyWith(
            status: data.isEmpty ? LoadStatus.empty : LoadStatus.success,
            data: data,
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
      (failure) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure)),
      (created) => _reloadAfterCorrection(created, emit),
    );
  }

  Future<void> _reloadAfterCorrection(TimekeepingCorrection created, Emitter<MyTimekeepingState> emit) async {
    // NOTE: Tải lại từ server sau khi gửi thành công để đồng bộ danh sách phiếu thật.
    _activeCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;
    final reloaded = await _getMyTimekeeping(cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;
    reloaded.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        final next = MyTimekeepingData(records: state.data.records, corrections: [created, ...state.data.corrections]);
        emit(
          state.copyWith(
            status: LoadStatus.success,
            data: next,
            submitStatus: SubmitStatus.success,
            clearSubmitFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
      (fresh) {
        emit(
          state.copyWith(
            status: fresh.isEmpty ? LoadStatus.empty : LoadStatus.success,
            data: fresh,
            submitStatus: SubmitStatus.success,
            clearSubmitFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
