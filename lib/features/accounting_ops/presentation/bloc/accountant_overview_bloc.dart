import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_overview_event.dart';
part 'accountant_overview_state.dart';

typedef _OverviewBundle = (
  Result<FinanceReportSummary>,
  Result<AccountingPeriodInfo>,
  Result<ProcurementOverview>,
  Result<DebtReportData>,
  Result<PayrollMonthSummary>,
  Result<AccountingSummaryReport>,
);

/// BLoC tải dữ liệu tổng quan tài chính theo tháng cho Tab 1 của Kế toán (`AC01`).
///
/// SECURITY / DATA INTEGRITY: Theo dõi lỗi độc lập cho từng nguồn API; tuyệt đối không xóa lỗi
/// hay quy trường `null` về `0 đ` khi chỉ 1 trong nhiều lệnh gọi song song thành công.
class AccountantOverviewBloc extends Bloc<AccountantOverviewEvent, AccountantOverviewState> {
  AccountantOverviewBloc(this._repo, {AccountingMonth? initialMonth})
    : super(AccountantOverviewState(month: initialMonth)) {
    on<AccountantOverviewStarted>(_onStarted, transformer: restartable());
    on<AccountantOverviewMonthChanged>(_onMonthChanged, transformer: restartable());
    on<AccountantOverviewRefreshed>(_onRefreshed, transformer: droppable());
  }

  final AccountingOpsRepository _repo;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(AccountantOverviewStarted event, Emitter<AccountantOverviewState> emit) async {
    final target = event.month ?? state.month;
    emit(_loadingState(target, clearCachedData: target != state.month));
    await _load(target, emit);
  }

  Future<void> _onMonthChanged(AccountantOverviewMonthChanged event, Emitter<AccountantOverviewState> emit) async {
    emit(_loadingState(event.month, clearCachedData: true));
    await _load(event.month, emit);
  }

  Future<void> _onRefreshed(AccountantOverviewRefreshed event, Emitter<AccountantOverviewState> emit) async {
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _load(state.month, emit);
  }

  AccountantOverviewState _loadingState(AccountingMonth month, {required bool clearCachedData}) {
    return state.copyWith(
      month: month,
      status: LoadStatus.loading,
      clearPeriodInfo: clearCachedData,
      clearFinanceReport: clearCachedData,
      clearProcurement: clearCachedData,
      clearDebtReport: clearCachedData,
      clearPayrollSummary: clearCachedData,
      clearAccountingSummary: clearCachedData,
      clearFailure: true,
      clearPeriodFailure: true,
      clearFinanceReportFailure: true,
      clearSummaryFailure: true,
      clearDebtFailure: true,
      clearProcurementFailure: true,
      clearPayrollFailure: true,
    );
  }

  Future<void> _load(AccountingMonth month, Emitter<AccountantOverviewState> emit) async {
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final bundle = await (
      _repo.getFinanceReport(month.periodKey, cancellation: c),
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      _repo.getProcurementOverview(month.periodKey, cancellation: c),
      _repo.getDebtReport(periodKey: month.periodKey, limit: 20, cancellation: c),
      _repo.getPayrollByMonth(month: month.month, year: month.year, cancellation: c),
      _repo.getAccountingSummary(month.monthKey, cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled) return;

    final next = _buildLoadedState(bundle);
    if (next != null) emit(next);
  }

  AccountantOverviewState? _buildLoadedState(_OverviewBundle bundle) {
    final failures = [
      bundle.$1.failureOrNull,
      bundle.$2.failureOrNull,
      bundle.$3.failureOrNull,
      bundle.$4.failureOrNull,
      bundle.$5.failureOrNull,
      bundle.$6.failureOrNull,
    ];
    if (failures.any((f) => f is CancelledFailure)) return null;
    final anySuccess = failures.any((f) => f == null);
    final firstFailure = failures.whereType<Failure>().firstOrNull;
    return _applyBundle(bundle, anySuccess: anySuccess, firstFailure: firstFailure);
  }

  AccountantOverviewState _applyBundle(_OverviewBundle b, {required bool anySuccess, required Failure? firstFailure}) {
    final (financeRes, periodRes, procRes, debtRes, payrollRes, summaryRes) = b;
    return state.copyWith(
      status: !anySuccess && firstFailure != null ? LoadStatus.failure : LoadStatus.success,
      financeReport: financeRes.valueOrNull,
      clearFinanceReport: !financeRes.isSuccess,
      periodInfo: periodRes.valueOrNull,
      clearPeriodInfo: !periodRes.isSuccess,
      procurement: procRes.valueOrNull,
      clearProcurement: !procRes.isSuccess,
      debtReport: debtRes.valueOrNull,
      clearDebtReport: !debtRes.isSuccess,
      payrollSummary: payrollRes.valueOrNull,
      clearPayrollSummary: !payrollRes.isSuccess,
      accountingSummary: summaryRes.valueOrNull,
      clearAccountingSummary: !summaryRes.isSuccess,
      failure: firstFailure,
      clearFailure: firstFailure == null,
      periodFailure: periodRes.failureOrNull,
      clearPeriodFailure: periodRes.isSuccess,
      financeReportFailure: financeRes.failureOrNull,
      clearFinanceReportFailure: financeRes.isSuccess,
      summaryFailure: summaryRes.failureOrNull,
      clearSummaryFailure: summaryRes.isSuccess,
      debtFailure: debtRes.failureOrNull,
      clearDebtFailure: debtRes.isSuccess,
      procurementFailure: procRes.failureOrNull,
      clearProcurementFailure: procRes.isSuccess,
      payrollFailure: payrollRes.failureOrNull,
      clearPayrollFailure: payrollRes.isSuccess,
      lastUpdated: anySuccess ? DateTime.now() : state.lastUpdated,
    );
  }
}
