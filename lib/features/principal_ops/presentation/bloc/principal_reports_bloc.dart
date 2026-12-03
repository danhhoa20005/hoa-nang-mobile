import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_report_entities.dart';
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

  Future<void> _onStarted(ReportsStarted e, Emitter<PrincipalReportsState> emit) async {
    final month = e.month ?? (state.month.isNotEmpty ? state.month : _currentMonth());
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        isVicePrincipal: e.isVicePrincipal,
        month: month,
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
    emit(state.copyWith(month: e.month, status: LoadStatus.loading, clearFailure: true, clearPartialFailure: true));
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

  Future<void> _loadActive(Emitter<PrincipalReportsState> emit) async {
    final month = state.month.isNotEmpty ? state.month : _currentMonth();
    final (startDate, endDate) = _monthBounds(month);

    if (state.isVicePrincipal) {
      await switch (state.vpSegment) {
        VicePrincipalReportSegment.quality => _loadClassQuality(startDate, endDate, emit),
        VicePrincipalReportSegment.absence => _loadAbsence(startDate, endDate, emit),
        VicePrincipalReportSegment.servings => _loadServings(emit),
      };
      return;
    }

    await switch (state.executiveSegment) {
      ExecutiveReportSegment.finance => _loadFinance(month, emit),
      ExecutiveReportSegment.quality => _loadClassQuality(startDate, endDate, emit),
      ExecutiveReportSegment.absence => _loadAbsence(startDate, endDate, emit),
      ExecutiveReportSegment.servings => _loadServings(emit),
      ExecutiveReportSegment.securityAudit => _loadSecurityAudit(startDate, endDate, emit),
    };
  }

  Future<void> _loadFinance(String month, Emitter<PrincipalReportsState> emit) async {
    final parts = month.split('-');
    final period = parts.length == 2 ? '${parts[1]}-${parts[0]}' : month;
    final res = await Future.wait<Object?>([
      _repository.getAccountingSummary(month),
      _repository.getFinanceReport(period),
    ]);
    if (emit.isDone) return;
    final accRes = res[0]! as Result<AccountingSummaryReport>;
    final finRes = res[1]! as Result<FinancePeriodReport>;
    if (!accRes.isSuccess && !finRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: accRes.failureOrNull ?? finRes.failureOrNull));
      return;
    }
    final partial = accRes.failureOrNull ?? finRes.failureOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        accountingSummary: accRes.valueOrNull ?? state.accountingSummary,
        financeReport: finRes.valueOrNull ?? state.financeReport,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadSecurityAudit(String startDate, String endDate, Emitter<PrincipalReportsState> emit) async {
    final res = await Future.wait<Object?>([
      _repository.getGuardReport(startDate: startDate, endDate: endDate),
      _repository.getHrAudit(fromDate: startDate, toDate: endDate),
    ]);
    if (emit.isDone) return;
    final guardRes = res[0]! as Result<GuardSummaryReport>;
    final auditRes = res[1]! as Result<List<HrAuditEntry>>;
    if (!guardRes.isSuccess && !auditRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: guardRes.failureOrNull ?? auditRes.failureOrNull));
      return;
    }
    final partial = guardRes.failureOrNull ?? auditRes.failureOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        guardReport: guardRes.valueOrNull ?? state.guardReport,
        hrAudit: auditRes.valueOrNull ?? state.hrAudit,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadClassQuality(String startDate, String endDate, Emitter<PrincipalReportsState> emit) async {
    final res = await _repository.getClassQualityReport(startDate: startDate, endDate: endDate);
    if (emit.isDone) return;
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

  Future<void> _loadAbsence(String startDate, String endDate, Emitter<PrincipalReportsState> emit) async {
    final res = await _repository.getAbsenceReport(startDate: startDate, endDate: endDate);
    if (emit.isDone) return;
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

  Future<void> _loadServings(Emitter<PrincipalReportsState> emit) async {
    final res = await _repository.getDailyServings(SchoolTime.todayKey());
    if (emit.isDone) return;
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
