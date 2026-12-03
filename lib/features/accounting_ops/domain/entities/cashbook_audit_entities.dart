import 'package:equatable/equatable.dart';

import 'cashbook_history_entities.dart';

export 'cashbook_history_entities.dart';

/// Một dòng giao dịch trên sổ quỹ (`GET /finance/cashbook` -> `data[]`).
class CashbookLedgerEntry extends Equatable {
  const CashbookLedgerEntry({
    required this.id,
    required this.source,
    required this.direction,
    required this.amount,
    required this.method,
    required this.party,
    this.paidAt,
    this.reference = '',
    this.documentNumber = '',
    this.period = '',
    this.category = '',
    this.issue = '',
  });

  final String id;
  final String source;
  final String direction;
  final DateTime? paidAt;
  final int amount;
  final String method;
  final String reference;
  final String documentNumber;
  final String party;
  final String period;
  final String category;
  final String issue;

  bool get isInflow => direction == 'in';

  @override
  List<Object?> get props => [
    id,
    source,
    direction,
    paidAt,
    amount,
    method,
    reference,
    documentNumber,
    party,
    period,
    category,
    issue,
  ];
}

/// Bản đối soát quỹ cuối ngày đã lưu (`daily[].reconciliation`).
class DailyReconciliationInfo extends Equatable {
  const DailyReconciliationInfo({
    required this.id,
    required this.actual,
    required this.bookSnapshot,
    required this.evidenceReference,
    required this.revision,
    required this.recordedByName,
    required this.status,
    this.note = '',
    this.updatedAt,
    this.history = const [],
  });

  final String id;
  final CashMethodTotals actual;
  final CashMethodTotals bookSnapshot;
  final String evidenceReference;
  final String note;
  final int revision;
  final String recordedByName;
  final DateTime? updatedAt;
  final String status;
  final List<DailyReconciliationHistoryEntry> history;

  @override
  List<Object?> get props => [
    id,
    actual,
    bookSnapshot,
    evidenceReference,
    note,
    revision,
    recordedByName,
    updatedAt,
    status,
    history,
  ];
}

/// Tổng hợp thu/chi và đối soát của một ngày làm việc (`GET /finance/cashbook` -> `daily[]`).
class CashbookDaySummary extends Equatable {
  const CashbookDaySummary({required this.workDate, required this.totals, this.reconciliation});

  final String workDate;
  final CashMethodTotals totals;
  final DailyReconciliationInfo? reconciliation;

  String get reconciliationStatus => reconciliation?.status ?? 'not_recorded';

  @override
  List<Object?> get props => [workDate, totals, reconciliation];
}

/// Ảnh chụp sổ quỹ trong khoảng ngày kèm siêu dữ liệu phân trang (`GET /finance/cashbook`).
class CashbookSnapshot extends Equatable {
  const CashbookSnapshot({
    required this.entries,
    required this.daily,
    required this.overall,
    required this.totalEntries,
    this.page = 1,
    this.totalPages = 1,
  });

  final List<CashbookLedgerEntry> entries;
  final List<CashbookDaySummary> daily;
  final CashMethodTotals overall;
  final int totalEntries;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [entries, daily, overall, totalEntries, page, totalPages];
}

/// Báo cáo tổng hợp kế toán tháng (`GET /reports/accounting-summary?month=YYYY-MM`).
class AccountingSummaryReport extends Equatable {
  const AccountingSummaryReport({
    required this.month,
    required this.period,
    required this.billed,
    required this.paidToDate,
    required this.remaining,
    required this.overdue,
    required this.payrollCount,
    required this.payrollTotalNet,
    required this.tuitionIncome,
    required this.tuitionRefundOutflow,
    required this.purchaseOutflow,
    required this.operatingOutflow,
    required this.payrollOutflow,
    required this.recordedNet,
    this.reconciliationMatched = 0,
    this.reconciliationDifference = 0,
    this.reconciliationNotRecorded = 0,
  });

  final String month;
  final String period;
  final int billed;
  final int paidToDate;
  final int remaining;
  final int overdue;
  final int payrollCount;
  final int payrollTotalNet;
  final int tuitionIncome;
  final int tuitionRefundOutflow;
  final int purchaseOutflow;
  final int operatingOutflow;
  final int payrollOutflow;
  final int recordedNet;
  final int reconciliationMatched;
  final int reconciliationDifference;
  final int reconciliationNotRecorded;

  int get totalOutflow => tuitionRefundOutflow + purchaseOutflow + operatingOutflow + payrollOutflow;

  @override
  List<Object?> get props => [
    month,
    period,
    billed,
    paidToDate,
    remaining,
    overdue,
    payrollCount,
    payrollTotalNet,
    tuitionIncome,
    tuitionRefundOutflow,
    purchaseOutflow,
    operatingOutflow,
    payrollOutflow,
    recordedNet,
    reconciliationMatched,
    reconciliationDifference,
    reconciliationNotRecorded,
  ];
}
