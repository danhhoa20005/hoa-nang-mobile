part of 'accountant_overview_bloc.dart';

/// Trạng thái màn hình Tổng quan tài chính của Kế toán (`AC01`).
///
/// NOTE: Lưu lỗi riêng theo từng nguồn dữ liệu để KHÔNG che lỗi thành `0 đ` khi chỉ một phần
/// các yêu cầu API song song thành công.
final class AccountantOverviewState extends Equatable {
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
    this.periodFailure,
    this.financeReportFailure,
    this.summaryFailure,
    this.debtFailure,
    this.procurementFailure,
    this.payrollFailure,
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
  final Failure? periodFailure;
  final Failure? financeReportFailure;
  final Failure? summaryFailure;
  final Failure? debtFailure;
  final Failure? procurementFailure;
  final Failure? payrollFailure;
  final DateTime? lastUpdated;

  /// SECURITY (`BIZ-03`): Fail-closed — chỉ mở thao tác ghi sổ khi kỳ kế toán xác nhận rõ `open`.
  bool get isPeriodClosed => !(periodInfo?.isOpen ?? false);

  /// Có ít nhất 1 nguồn dữ liệu phụ bị lỗi tải.
  bool get hasPartialFailures =>
      periodFailure != null ||
      financeReportFailure != null ||
      summaryFailure != null ||
      debtFailure != null ||
      procurementFailure != null ||
      payrollFailure != null;

  /// Danh sách nhãn các nguồn chưa tải được để hiển thị rõ trong banner thử lại.
  List<String> get failedSourceLabels => [
    if (periodFailure != null) PureL10n.pAcctSourcePeriod(),
    if (financeReportFailure != null) PureL10n.pAcctSourceFinanceReport(),
    if (summaryFailure != null) PureL10n.pAcctSourceSummary(),
    if (debtFailure != null) PureL10n.pAcctSourceTuitionDebt(),
    if (procurementFailure != null) PureL10n.pAcctSourceProcurement(),
    if (payrollFailure != null) PureL10n.pAcctSourcePayroll(),
  ];

  /// Tổng phải thu kỳ hiện tại; `null` khi cả báo cáo học phí và tổng hợp kế toán đều chưa tải được.
  int? get resolvedTotalBilled => financeReport?.totalAmount ?? accountingSummary?.billed;

  /// Tổng đã thu kỳ hiện tại; `null` khi nguồn tương ứng chưa tải được (KHÔNG ép về 0 đ).
  int? get resolvedTotalPaid => financeReport?.totalPaid ?? accountingSummary?.paidToDate;

  /// Công nợ còn lại; `null` khi cả báo cáo học phí và báo cáo công nợ đều chưa tải được.
  int? get resolvedTotalRemaining => financeReport?.totalRemaining ?? debtReport?.totalDebt;

  /// Nợ quá hạn; `null` khi cả báo cáo công nợ và tổng hợp kế toán đều chưa tải được.
  int? get resolvedOverdueDebt => debtReport?.overdueDebt ?? accountingSummary?.overdue;

  /// Tổng chi & quỹ lương kỳ hiện tại; `null` khi cả tổng hợp kế toán và bảng lương đều chưa tải được.
  int? get resolvedTotalOutflow {
    final s = accountingSummary;
    if (s != null) return s.totalOutflow;
    return payrollSummary?.totalNet;
  }

  AccountantOverviewState copyWith({
    AccountingMonth? month,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    bool clearPeriodInfo = false,
    FinanceReportSummary? financeReport,
    bool clearFinanceReport = false,
    ProcurementOverview? procurement,
    bool clearProcurement = false,
    DebtReportData? debtReport,
    bool clearDebtReport = false,
    PayrollMonthSummary? payrollSummary,
    bool clearPayrollSummary = false,
    AccountingSummaryReport? accountingSummary,
    bool clearAccountingSummary = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? periodFailure,
    bool clearPeriodFailure = false,
    Failure? financeReportFailure,
    bool clearFinanceReportFailure = false,
    Failure? summaryFailure,
    bool clearSummaryFailure = false,
    Failure? debtFailure,
    bool clearDebtFailure = false,
    Failure? procurementFailure,
    bool clearProcurementFailure = false,
    Failure? payrollFailure,
    bool clearPayrollFailure = false,
    DateTime? lastUpdated,
  }) {
    return AccountantOverviewState(
      month: month ?? this.month,
      status: status ?? this.status,
      periodInfo: clearPeriodInfo ? null : (periodInfo ?? this.periodInfo),
      financeReport: clearFinanceReport ? null : (financeReport ?? this.financeReport),
      procurement: clearProcurement ? null : (procurement ?? this.procurement),
      debtReport: clearDebtReport ? null : (debtReport ?? this.debtReport),
      payrollSummary: clearPayrollSummary ? null : (payrollSummary ?? this.payrollSummary),
      accountingSummary: clearAccountingSummary ? null : (accountingSummary ?? this.accountingSummary),
      failure: clearFailure ? null : (failure ?? this.failure),
      periodFailure: clearPeriodFailure ? null : (periodFailure ?? this.periodFailure),
      financeReportFailure: clearFinanceReportFailure ? null : (financeReportFailure ?? this.financeReportFailure),
      summaryFailure: clearSummaryFailure ? null : (summaryFailure ?? this.summaryFailure),
      debtFailure: clearDebtFailure ? null : (debtFailure ?? this.debtFailure),
      procurementFailure: clearProcurementFailure ? null : (procurementFailure ?? this.procurementFailure),
      payrollFailure: clearPayrollFailure ? null : (payrollFailure ?? this.payrollFailure),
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
    periodFailure,
    financeReportFailure,
    summaryFailure,
    debtFailure,
    procurementFailure,
    payrollFailure,
    lastUpdated,
  ];
}
