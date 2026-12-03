import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'my_staffing_event.dart';
part 'my_staffing_state.dart';

/// BLoC lịch phân công cá nhân (`GET /hr/my-staffing?date=YYYY-MM-DD`).
class MyStaffingBloc extends Bloc<MyStaffingEvent, MyStaffingState> {
  MyStaffingBloc(this._getMyStaffing, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(MyStaffingState(selectedDate: SchoolTime.now((clock ?? DateTime.now)()))) {
    on<MyStaffingLoaded>(_onLoad, transformer: restartable());
    on<MyStaffingRefreshed>(_onRefresh, transformer: restartable());
  }

  final GetMyStaffing _getMyStaffing;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

  Future<void> _onLoad(MyStaffingLoaded event, Emitter<MyStaffingState> emit) {
    return _fetch(event.date, isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(MyStaffingRefreshed event, Emitter<MyStaffingState> emit) {
    return _fetch(state.selectedDate, isRefresh: true, emit: emit);
  }

  Future<void> _fetch(DateTime date, {required bool isRefresh, required Emitter<MyStaffingState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final dateKey = SchoolTime.dateKey(date);
    final sameDate = SchoolTime.dateKey(state.selectedDate) == dateKey;
    final hasContent = sameDate && state.data != null && !state.data!.isEmpty;
    emit(
      state.copyWith(
        selectedDate: date,
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearData: !sameDate,
        clearFailure: true,
      ),
    );

    final result = await _getMyStaffing(date: dateKey, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || SchoolTime.dateKey(state.selectedDate) != dateKey) return;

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

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
