part of 'accountant_overview_bloc.dart';

/// Trạng thái màn hình Tổng quan tài chính của Kế toán.
class AccountantOverviewState extends Equatable {
  AccountantOverviewState({
    AccountingMonth? month,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.financeReport,
    this.procurement,
    this.debtReport,
    this.payrollSummary,
    this.accountingSummary,
    this.failure,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final FinanceReportSummary? financeReport;
  final ProcurementOverview? procurement;
  final DebtReportData? debtReport;
  final PayrollMonthSummary? payrollSummary;
  final AccountingSummaryReport? accountingSummary;
  final Failure? failure;
  final DateTime? lastUpdated;

  bool get isPeriodClosed => periodInfo?.isClosed ?? false;

  /// Tổng chi thực tế + quỹ lương kỳ đang xem.
  int get totalOutflowAndPayroll {
    final s = accountingSummary;
    if (s != null) return s.totalOutflow;
    return payrollSummary?.totalNet ?? 0;
  }

  AccountantOverviewState copyWith({
    AccountingMonth? month,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    FinanceReportSummary? financeReport,
    ProcurementOverview? procurement,
    DebtReportData? debtReport,
    PayrollMonthSummary? payrollSummary,
    AccountingSummaryReport? accountingSummary,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return AccountantOverviewState(
      month: month ?? this.month,
      status: status ?? this.status,
      periodInfo: periodInfo ?? this.periodInfo,
      financeReport: financeReport ?? this.financeReport,
      procurement: procurement ?? this.procurement,
      debtReport: debtReport ?? this.debtReport,
      payrollSummary: payrollSummary ?? this.payrollSummary,
      accountingSummary: accountingSummary ?? this.accountingSummary,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    month,
    status,
    periodInfo,
    financeReport,
    procurement,
    debtReport,
    payrollSummary,
    accountingSummary,
    failure,
    lastUpdated,
  ];
}
