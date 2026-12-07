import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../../domain/usecases/staff_payroll_usecases.dart';

part 'my_payroll_event.dart';
part 'my_payroll_state.dart';

/// BLoC phiếu lương cá nhân (`GET /hr/my-payroll?month=&year=`).
class MyPayrollBloc extends Bloc<MyPayrollEvent, MyPayrollState> {
  MyPayrollBloc(this._getMyPayroll, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(_initialState(clock ?? DateTime.now)) {
    on<MyPayrollRequested>(_onRequested, transformer: restartable());
    on<MyPayrollRefreshed>(_onRefreshed, transformer: restartable());
  }

  static MyPayrollState _initialState(DateTime Function() clock) {
    final now = SchoolTime.now(clock());
    return MyPayrollState(month: now.month, year: now.year);
  }

  final GetMyPayroll _getMyPayroll;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

  Future<void> _onRequested(MyPayrollRequested event, Emitter<MyPayrollState> emit) {
    return _fetch(month: event.month, year: event.year, isRefresh: false, emit: emit);
  }

  Future<void> _onRefreshed(MyPayrollRefreshed event, Emitter<MyPayrollState> emit) {
    return _fetch(month: state.month, year: state.year, isRefresh: true, emit: emit);
  }

  Future<void> _fetch({
    required int month,
    required int year,
    required bool isRefresh,
    required Emitter<MyPayrollState> emit,
  }) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final samePeriod = state.month == month && state.year == year;
    final hasContent = samePeriod && state.payroll != null;
    emit(
      state.copyWith(
        month: month,
        year: year,
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearPayroll: !samePeriod,
        clearFailure: true,
      ),
    );

    final result = await _getMyPayroll(month: month, year: year, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || state.month != month || state.year != year) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure, clearPayroll: true));
        }
      },
      (data) {
        final slip = data.payroll;
        if (slip != null && (slip.month != month || slip.year != year)) {
          emit(
            state.copyWith(
              status: LoadStatus.failure,
              failure: const MalformedResponseFailure(message: 'Payroll period mismatch'),
              clearPayroll: true,
            ),
          );
          return;
        }
        emit(
          MyPayrollState(
            status: slip == null ? LoadStatus.empty : LoadStatus.success,
            month: month,
            year: year,
            employee: data.employee,
            payroll: slip,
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
