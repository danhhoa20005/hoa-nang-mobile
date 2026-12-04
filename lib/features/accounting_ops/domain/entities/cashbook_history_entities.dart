import 'package:equatable/equatable.dart';

/// Tổng thu/chi theo kênh thanh toán (tiền mặt, chuyển khoản, ví điện tử).
class CashMethodTotals extends Equatable {
  const CashMethodTotals({
    required this.cashIn,
    required this.cashOut,
    required this.bankIn,
    required this.bankOut,
    required this.walletIn,
    required this.walletOut,
    this.unknownAmount = 0,
    this.issues = 0,
    this.count = 0,
  });

  static const empty = CashMethodTotals(cashIn: 0, cashOut: 0, bankIn: 0, bankOut: 0, walletIn: 0, walletOut: 0);

  final int cashIn;
  final int cashOut;
  final int bankIn;
  final int bankOut;
  final int walletIn;
  final int walletOut;
  final int unknownAmount;
  final int issues;
  final int count;

  int get totalIn => cashIn + bankIn + walletIn;
  int get totalOut => cashOut + bankOut + walletOut;
  int get netCash => cashIn - cashOut;
  int get netBank => bankIn - bankOut;
  int get netWallet => walletIn - walletOut;
  int get netTotal => totalIn - totalOut;

  @override
  List<Object?> get props => [cashIn, cashOut, bankIn, bankOut, walletIn, walletOut, unknownAmount, issues, count];
}

/// Một mốc chỉnh sửa lịch sử đối soát quỹ cuối ngày (`daily[].reconciliation.history[]`).
class DailyReconciliationHistoryEntry extends Equatable {
  const DailyReconciliationHistoryEntry({
    required this.revision,
    required this.actual,
    required this.bookSnapshot,
    required this.evidenceReference,
    required this.changedByName,
    this.note = '',
    this.changeReason = '',
    this.changedAt,
  });

  final int revision;
  final CashMethodTotals actual;
  final CashMethodTotals bookSnapshot;
  final String evidenceReference;
  final String note;
  final String changedByName;
  final DateTime? changedAt;
  final String changeReason;

  @override
  List<Object?> get props => [
    revision,
    actual,
    bookSnapshot,
    evidenceReference,
    note,
    changedByName,
    changedAt,
    changeReason,
  ];
}

/// Dòng nhật ký kiểm toán lương (`GET /hr/audit?category=payroll`).
class PayrollAuditLogEntry extends Equatable {
  const PayrollAuditLogEntry({
    required this.id,
    required this.source,
    required this.category,
    required this.operation,
    required this.actorName,
    required this.actorRole,
    required this.action,
    this.occurredAt,
    this.targetType = '',
    this.targetId = '',
    this.reason = '',
    this.result = 'unknown',
    this.changes = const [],
  });

  final String id;
  final String source;
  final DateTime? occurredAt;
  final String category;
  final String operation;
  final String actorName;
  final String actorRole;
  final String action;
  final String targetType;
  final String targetId;
  final String reason;
  final String result;
  final List<String> changes;

  @override
  List<Object?> get props => [
    id,
    source,
    occurredAt,
    category,
    operation,
    actorName,
    actorRole,
    action,
    targetType,
    targetId,
    reason,
    result,
    changes,
  ];
}

/// Một trang kết quả nhật ký kiểm toán lương kèm tổng số bản ghi (`GET /hr/audit?category=payroll`).
class PayrollAuditPageData extends Equatable {
  const PayrollAuditPageData({required this.items, this.page = 1, this.pageSize = 10, int? total})
    : total = total ?? items.length;

  final List<PayrollAuditLogEntry> items;
  final int page;
  final int pageSize;
  final int total;

  int get totalPages => total <= 0 || pageSize <= 0 ? 1 : ((total + pageSize - 1) ~/ pageSize);
  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [items, page, pageSize, total];
}
