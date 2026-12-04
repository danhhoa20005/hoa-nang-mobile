import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/repositories/hr_drilldown_repository.dart';
import 'hr_timetable_event.dart';
import 'hr_timetable_state.dart';

export 'hr_timetable_event.dart';
export 'hr_timetable_state.dart';

/// BLoC tải lịch làm việc nhiều ngày (`GET /hr/staffing/timetable`, `HR10`).
class HrTimetableBloc extends Bloc<HrTimetableEvent, HrTimetableState> {
  HrTimetableBloc(this._repo, {DateTime? initialStartDate})
    : super(HrTimetableState(startDate: initialStartDate ?? SchoolTime.now())) {
    on<HrTimetableStarted>(_onStarted, transformer: restartable());
    on<HrTimetableRangeShifted>(_onShifted, transformer: restartable());
    on<HrTimetableDaySelected>((e, emit) => emit(state.copyWith(selectedDateKey: e.dateKey)));
    on<HrTimetableRefreshed>(_onRefreshed, transformer: restartable());
  }

  final HrDrilldownRepository _repo;
  int _loadGen = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(HrTimetableStarted e, Emitter<HrTimetableState> emit) =>
      _load(emit, startDate: e.startDate ?? state.startDate, days: e.days, refreshing: false);

  Future<void> _onShifted(HrTimetableRangeShifted e, Emitter<HrTimetableState> emit) {
    final d = state.startDate;
    return _load(emit, startDate: DateTime(d.year, d.month, d.day + e.deltaDays), days: state.days, refreshing: true);
  }

  Future<void> _onRefreshed(HrTimetableRefreshed e, Emitter<HrTimetableState> emit) =>
      _load(emit, startDate: state.startDate, days: state.days, refreshing: true);

  Future<void> _load(
    Emitter<HrTimetableState> emit, {
    required DateTime startDate,
    required int days,
    required bool refreshing,
  }) async {
    final gen = ++_loadGen;
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final normalized = DateTime(startDate.year, startDate.month, startDate.day);
    emit(
      state.copyWith(
        startDate: normalized,
        days: days,
        status: refreshing ? LoadStatus.refreshing : LoadStatus.loading,
        clearFailure: true,
      ),
    );
    final res = await _repo.getStaffingTimetable(
      startDate: SchoolTime.dateKey(normalized),
      days: days,
      cancellation: c,
    );
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, failure: f));
      },
      (report) {
        final nextSelected = report.days.any((d) => d.date == state.selectedDateKey)
            ? state.selectedDateKey
            : (report.days.isNotEmpty ? report.days.first.date : null);
        emit(
          state.copyWith(
            status: report.days.isEmpty ? LoadStatus.empty : LoadStatus.success,
            report: report,
            selectedDateKey: nextSelected,
            clearFailure: true,
          ),
        );
      },
    );
  }
}
