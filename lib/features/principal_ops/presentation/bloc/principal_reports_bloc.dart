import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_reports_event_state.dart';

export 'principal_reports_event_state.dart';

/// BLoC tải báo cáo theo tháng với phân tách nghiêm ngặt giữa Hiệu trưởng và Phó Hiệu trưởng (`PR05`).
class PrincipalReportsBloc extends Bloc<PrincipalReportsEvent, PrincipalReportsState> {
  PrincipalReportsBloc(this._repository) : super(const PrincipalReportsState()) {
    on<ReportsStarted>(_onStarted, transformer: restartable());
    on<ReportsRefreshed>(_onRefreshed, transformer: restartable());
    on<ReportsMonthChanged>(_onMonthChanged, transformer: restartable());
    on<ExecutiveReportSegmentChanged>(_onExecSegment, transformer: restartable());
    on<VpReportSegmentChanged>(_onVpSegment, transformer: restartable());
  }

  final PrincipalOpsRepository _repository;
  int _loadGen = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(ReportsStarted e, Emitter<PrincipalReportsState> emit) async {
    final month = e.month ?? (state.month.isNotEmpty ? state.month : _currentMonth());
    final monthChanged = state.month.isNotEmpty && state.month != month;
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        isVicePrincipal: e.isVicePrincipal,
        month: month,
        clearAccountingSummary: monthChanged,
        clearFinanceReport: monthChanged,
        clearClassQuality: monthChanged,
        clearGuardReport: monthChanged,
        hrAudit: monthChanged ? const [] : null,
        clearAbsenceReport: monthChanged,
        clearFailure: true,
        clearPartialFailure: true,
      ),
    );
    await _loadActive(emit);
  }

  Future<void> _onRefreshed(ReportsRefreshed e, Emitter<PrincipalReportsState> emit) async {
    emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true, clearPartialFailure: true));
    await _loadActive(emit);
  }

  Future<void> _onMonthChanged(ReportsMonthChanged e, Emitter<PrincipalReportsState> emit) async {
    emit(
      state.copyWith(
        month: e.month,
        status: LoadStatus.loading,
        clearAccountingSummary: true,
        clearFinanceReport: true,
        clearClassQuality: true,
        clearGuardReport: true,
        hrAudit: const [],
        clearAbsenceReport: true,
        clearFailure: true,
        clearPartialFailure: true,
      ),
    );
    await _loadActive(emit);
  }

  Future<void> _onExecSegment(ExecutiveReportSegmentChanged e, Emitter<PrincipalReportsState> emit) async {
    emit(
      state.copyWith(
        executiveSegment: e.segment,
        status: LoadStatus.loading,
        clearFailure: true,
        clearPartialFailure: true,
      ),
    );
    await _loadActive(emit);
  }

  Future<void> _onVpSegment(VpReportSegmentChanged e, Emitter<PrincipalReportsState> emit) async {
    emit(
      state.copyWith(vpSegment: e.segment, status: LoadStatus.loading, clearFailure: true, clearPartialFailure: true),
    );
    await _loadActive(emit);
  }

  bool _isStale(
    Cancellation c,
    int gen, {
    required bool isVp,
    required String month,
    ExecutiveReportSegment? execSeg,
    VicePrincipalReportSegment? vpSeg,
  }) =>
      c.isCancelled ||
      gen != _loadGen ||
      state.isVicePrincipal != isVp ||
      (state.month.isNotEmpty && state.month != month) ||
      (execSeg != null && state.executiveSegment != execSeg) ||
      (vpSeg != null && state.vpSegment != vpSeg);

  Future<void> _loadActive(Emitter<PrincipalReportsState> emit) async {
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final gen = ++_loadGen;
    final month = state.month.isNotEmpty ? state.month : _currentMonth();
    final (startDate, endDate) = _monthBounds(month);

    if (state.isVicePrincipal) {
      await switch (state.vpSegment) {
        VicePrincipalReportSegment.quality => _loadClassQuality(
          emit,
          startDate: startDate,
          endDate: endDate,
          month: month,
          isVp: true,
          c: c,
          gen: gen,
        ),
        VicePrincipalReportSegment.absence => _loadAbsence(
          emit,
          startDate: startDate,
          endDate: endDate,
          month: month,
          isVp: true,
          c: c,
          gen: gen,
        ),
        VicePrincipalReportSegment.servings => _loadServings(emit, month: month, isVp: true, c: c, gen: gen),
      };
      return;
    }

    await switch (state.executiveSegment) {
      ExecutiveReportSegment.finance => _loadFinance(emit, month: month, c: c, gen: gen),
      ExecutiveReportSegment.quality => _loadClassQuality(
        emit,
        startDate: startDate,
        endDate: endDate,
        month: month,
        isVp: false,
        c: c,
        gen: gen,
      ),
      ExecutiveReportSegment.absence => _loadAbsence(
        emit,
        startDate: startDate,
        endDate: endDate,
        month: month,
        isVp: false,
        c: c,
        gen: gen,
      ),
      ExecutiveReportSegment.servings => _loadServings(emit, month: month, isVp: false, c: c, gen: gen),
      ExecutiveReportSegment.securityAudit => _loadSecurityAudit(
        emit,
        startDate: startDate,
        endDate: endDate,
        month: month,
        c: c,
        gen: gen,
      ),
    };
  }

  Future<void> _loadFinance(
    Emitter<PrincipalReportsState> emit, {
    required String month,
    required Cancellation c,
    required int gen,
  }) async {
    final parts = month.split('-');
    final period = parts.length == 2 ? '${parts[1]}-${parts[0]}' : month;
    final (accRes, finRes) = await (
      _repository.getAccountingSummary(month, cancellation: c),
      _repository.getFinanceReport(period, cancellation: c),
    ).wait;
    if (emit.isDone || _isStale(c, gen, isVp: false, month: month, execSeg: ExecutiveReportSegment.finance)) return;
    if (accRes.failureOrNull is CancelledFailure || finRes.failureOrNull is CancelledFailure) return;
    if (!accRes.isSuccess && !finRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: accRes.failureOrNull ?? finRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = accRes.failureOrNull ?? finRes.failureOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        accountingSummary: accRes.valueOrNull,
        clearAccountingSummary: !accRes.isSuccess,
        financeReport: finRes.valueOrNull,
        clearFinanceReport: !finRes.isSuccess,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadSecurityAudit(
    Emitter<PrincipalReportsState> emit, {
    required String startDate,
    required String endDate,
    required String month,
    required Cancellation c,
    required int gen,
  }) async {
    final (guardRes, auditRes) = await (
      _repository.getGuardReport(startDate: startDate, endDate: endDate, cancellation: c),
      _repository.getHrAudit(fromDate: startDate, toDate: endDate, cancellation: c),
    ).wait;
    if (emit.isDone || _isStale(c, gen, isVp: false, month: month, execSeg: ExecutiveReportSegment.securityAudit)) {
      return;
    }
    if (guardRes.failureOrNull is CancelledFailure || auditRes.failureOrNull is CancelledFailure) return;
    if (!guardRes.isSuccess && !auditRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: guardRes.failureOrNull ?? auditRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = guardRes.failureOrNull ?? auditRes.failureOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        guardReport: guardRes.valueOrNull,
        clearGuardReport: !guardRes.isSuccess,
        hrAudit: auditRes.valueOrNull ?? const [],
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadClassQuality(
    Emitter<PrincipalReportsState> emit, {
    required String startDate,
    required String endDate,
    required String month,
    required bool isVp,
    required Cancellation c,
    required int gen,
  }) async {
    final res = await _repository.getClassQualityReport(startDate: startDate, endDate: endDate, cancellation: c);
    if (emit.isDone ||
        _isStale(
          c,
          gen,
          isVp: isVp,
          month: month,
          execSeg: isVp ? null : ExecutiveReportSegment.quality,
          vpSeg: isVp ? VicePrincipalReportSegment.quality : null,
        )) {
      return;
    }
    if (res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (v) => emit(
        state.copyWith(
          status: LoadStatus.success,
          classQuality: v,
          clearFailure: true,
          clearPartialFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _loadAbsence(
    Emitter<PrincipalReportsState> emit, {
    required String startDate,
    required String endDate,
    required String month,
    required bool isVp,
    required Cancellation c,
    required int gen,
  }) async {
    final res = await _repository.getAbsenceReport(startDate: startDate, endDate: endDate, cancellation: c);
    if (emit.isDone ||
        _isStale(
          c,
          gen,
          isVp: isVp,
          month: month,
          execSeg: isVp ? null : ExecutiveReportSegment.absence,
          vpSeg: isVp ? VicePrincipalReportSegment.absence : null,
        )) {
      return;
    }
    if (res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (v) => emit(
        state.copyWith(
          status: LoadStatus.success,
          absenceReport: v,
          clearFailure: true,
          clearPartialFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _loadServings(
    Emitter<PrincipalReportsState> emit, {
    required String month,
    required bool isVp,
    required Cancellation c,
    required int gen,
  }) async {
    final res = await _repository.getDailyServings(SchoolTime.todayKey(), cancellation: c);
    if (emit.isDone ||
        _isStale(
          c,
          gen,
          isVp: isVp,
          month: month,
          execSeg: isVp ? null : ExecutiveReportSegment.servings,
          vpSeg: isVp ? VicePrincipalReportSegment.servings : null,
        )) {
      return;
    }
    if (res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (v) => emit(
        state.copyWith(
          status: LoadStatus.success,
          dailyServings: v,
          clearFailure: true,
          clearPartialFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  static String _currentMonth() {
    final now = SchoolTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  static (String, String) _monthBounds(String month) {
    final parts = month.split('-');
    final now = SchoolTime.now();
    final year = int.tryParse(parts.first) ?? now.year;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? now.month) : now.month;
    final start = '${year.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-01';
    final lastDay = DateTime.utc(year, m + 1, 0);
    final end =
        '${lastDay.year.toString().padLeft(4, '0')}-${lastDay.month.toString().padLeft(2, '0')}-${lastDay.day.toString().padLeft(2, '0')}';
    final today = SchoolTime.todayKey();
    final clampedEnd = end.compareTo(today) > 0 && start.compareTo(today) <= 0 ? today : end;
    return (start, clampedEnd);
  }
}
