import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/repositories/accounting_detail_repository.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_quick_report_event.dart';
part 'accountant_quick_report_state.dart';

typedef _QuickReportBundle = (
  Result<AccountingSummaryReport>,
  Result<AccountingSummaryReport>,
  Result<AccountingSummaryReport>,
  Result<FinanceReportSummary>,
  Result<List<SavedPeriodicReport>>,
);

/// BLoC tải Báo cáo nhanh 3 tháng gần nhất (`GET /reports/accounting-summary`, `/reports/finance`)
/// và kho báo cáo định kỳ đã lưu (`GET /reports`, `/reports/:id`) cho `AC12`.
class AccountantQuickReportBloc extends Bloc<AccountantQuickReportEvent, AccountantQuickReportState> {
  AccountantQuickReportBloc(this._opsRepo, this._detailRepo) : super(AccountantQuickReportState()) {
    on<AccountantQuickReportLoaded>(_onLoaded, transformer: restartable());
    on<AccountantSavedReportDetailLoaded>(_onDetailLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _opsRepo;
  final AccountingDetailRepository _detailRepo;
  Cancellation? _loadCancel;
  Cancellation? _detailCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _detailCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(AccountantQuickReportLoaded event, Emitter<AccountantQuickReportState> emit) async {
    final m0 = event.month;
    final m1 = m0.previous();
    final m2 = m1.previous();
    emit(
      state.copyWith(
        month: m0,
        status: LoadStatus.loading,
        clearSelectedReport: true,
        clearFailure: true,
        clearFinanceReportFailure: true,
        clearSavedReportsFailure: true,
      ),
    );

    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final bundle = await (
      _opsRepo.getAccountingSummary(m0.monthKey, cancellation: c),
      _opsRepo.getAccountingSummary(m1.monthKey, cancellation: c),
      _opsRepo.getAccountingSummary(m2.monthKey, cancellation: c),
      _opsRepo.getFinanceReport(m0.periodKey, cancellation: c),
      _detailRepo.getSavedReports(limit: 20, cancellation: c),
    ).wait;
    if (emit.isDone) return;

    final next = _buildNextState(bundle, months: (m0, m1, m2));
    if (next != null) emit(next);
  }

  AccountantQuickReportState? _buildNextState(
    _QuickReportBundle bundle, {
    required (AccountingMonth, AccountingMonth, AccountingMonth) months,
  }) {
    final (s0, s1, s2, finRes, repRes) = bundle;
    final (m0, m1, m2) = months;
    final failures = [s0.failureOrNull, s1.failureOrNull, s2.failureOrNull, finRes.failureOrNull, repRes.failureOrNull];
    if (failures.any((f) => f is CancelledFailure)) return null;

    final anySuccess = s0.isSuccess || s1.isSuccess || s2.isSuccess || finRes.isSuccess || repRes.isSuccess;
    if (!anySuccess) {
      return state.copyWith(status: LoadStatus.failure, failure: failures.whereType<Failure>().firstOrNull);
    }

    final comparisons = [
      MonthlyComparisonEntry(month: m0, summary: s0.valueOrNull, failure: s0.failureOrNull),
      MonthlyComparisonEntry(month: m1, summary: s1.valueOrNull, failure: s1.failureOrNull),
      MonthlyComparisonEntry(month: m2, summary: s2.valueOrNull, failure: s2.failureOrNull),
    ];
    return state.copyWith(
      status: LoadStatus.success,
      comparisons: List.unmodifiable(comparisons),
      currentFinanceReport: finRes.valueOrNull,
      clearFinanceReport: !finRes.isSuccess,
      financeReportFailure: finRes.failureOrNull,
      clearFinanceReportFailure: finRes.isSuccess,
      savedReports: List.unmodifiable(repRes.valueOrNull ?? const []),
      savedReportsFailure: repRes.failureOrNull,
      clearSavedReportsFailure: repRes.isSuccess,
      lastUpdated: DateTime.now(),
      clearFailure: true,
    );
  }

  Future<void> _onDetailLoaded(
    AccountantSavedReportDetailLoaded event,
    Emitter<AccountantQuickReportState> emit,
  ) async {
    emit(state.copyWith(detailStatus: LoadStatus.loading, clearSelectedReport: true, clearDetailFailure: true));
    _detailCancel?.cancel();
    final c = _detailCancel = Cancellation();
    final res = await _detailRepo.getSavedReportDetail(event.reportId, cancellation: c);
    if (emit.isDone) return;
    res.fold((f) {
      if (f is CancelledFailure) return;
      emit(state.copyWith(detailStatus: LoadStatus.failure, detailFailure: f));
    }, (report) => emit(state.copyWith(detailStatus: LoadStatus.success, selectedReport: report)));
  }
}
