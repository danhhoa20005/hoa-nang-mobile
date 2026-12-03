part of 'accountant_quick_report_bloc.dart';

/// Một mốc tháng trong bảng so sánh 3 tháng gần nhất trên `AC12`.
final class MonthlyComparisonEntry extends Equatable {
  const MonthlyComparisonEntry({required this.month, this.summary, this.failure});

  final AccountingMonth month;
  final AccountingSummaryReport? summary;
  final Failure? failure;

  @override
  List<Object?> get props => [month, summary, failure];
}

/// Trạng thái màn Báo cáo nhanh (`AC12`).
final class AccountantQuickReportState extends Equatable {
  AccountantQuickReportState({
    AccountingMonth? month,
    this.status = LoadStatus.initial,
    this.comparisons = const [],
    this.currentFinanceReport,
    this.financeReportFailure,
    this.savedReports = const [],
    this.savedReportsFailure,
    this.detailStatus = LoadStatus.initial,
    this.selectedReport,
    this.detailFailure,
    this.failure,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final LoadStatus status;
  final List<MonthlyComparisonEntry> comparisons;
  final FinanceReportSummary? currentFinanceReport;
  final Failure? financeReportFailure;
  final List<SavedPeriodicReport> savedReports;
  final Failure? savedReportsFailure;
  final LoadStatus detailStatus;
  final SavedPeriodicReport? selectedReport;
  final Failure? detailFailure;
  final Failure? failure;
  final DateTime? lastUpdated;

  bool get hasPartialFailures =>
      financeReportFailure != null || savedReportsFailure != null || comparisons.any((c) => c.failure != null);

  AccountantQuickReportState copyWith({
    AccountingMonth? month,
    LoadStatus? status,
    List<MonthlyComparisonEntry>? comparisons,
    FinanceReportSummary? currentFinanceReport,
    bool clearFinanceReport = false,
    Failure? financeReportFailure,
    bool clearFinanceReportFailure = false,
    List<SavedPeriodicReport>? savedReports,
    Failure? savedReportsFailure,
    bool clearSavedReportsFailure = false,
    LoadStatus? detailStatus,
    SavedPeriodicReport? selectedReport,
    bool clearSelectedReport = false,
    Failure? detailFailure,
    bool clearDetailFailure = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return AccountantQuickReportState(
      month: month ?? this.month,
      status: status ?? this.status,
      comparisons: comparisons ?? this.comparisons,
      currentFinanceReport: clearFinanceReport ? null : (currentFinanceReport ?? this.currentFinanceReport),
      financeReportFailure: clearFinanceReportFailure ? null : (financeReportFailure ?? this.financeReportFailure),
      savedReports: savedReports ?? this.savedReports,
      savedReportsFailure: clearSavedReportsFailure ? null : (savedReportsFailure ?? this.savedReportsFailure),
      detailStatus: detailStatus ?? this.detailStatus,
      selectedReport: clearSelectedReport ? null : (selectedReport ?? this.selectedReport),
      detailFailure: clearDetailFailure ? null : (detailFailure ?? this.detailFailure),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    month,
    status,
    comparisons,
    currentFinanceReport,
    financeReportFailure,
    savedReports,
    savedReportsFailure,
    detailStatus,
    selectedReport,
    detailFailure,
    failure,
    lastUpdated,
  ];
}
