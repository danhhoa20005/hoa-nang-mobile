import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../l10n/gen/pure_l10n.dart';

/// Kỳ tháng kế toán chuẩn (`YYYY-MM` và `MM-YYYY`) kèm biên ngày làm việc cho sổ quỹ.
class AccountingMonth extends Equatable {
  const AccountingMonth({required this.year, required this.month})
    : assert(month >= 1 && month <= 12, 'Month must be in range 1..12');

  /// Lấy kỳ tháng hiện tại theo giờ trường (Asia/Ho_Chi_Minh, UTC+7).
  factory AccountingMonth.current([DateTime? clock]) {
    final now = SchoolTime.now(clock);
    return AccountingMonth(year: now.year, month: now.month);
  }

  /// Parse chuỗi `YYYY-MM` thành [AccountingMonth] nếu hợp lệ.
  static AccountingMonth? tryParseMonthKey(String? raw) {
    if (raw == null) return null;
    final m = RegExp(r'^(20\d{2})-(0[1-9]|1[0-2])$').firstMatch(raw.trim());
    if (m == null) return null;
    return AccountingMonth(year: int.parse(m.group(1)!), month: int.parse(m.group(2)!));
  }

  final int year;
  final int month;

  String get _mm => month.toString().padLeft(2, '0');

  /// Khóa tháng dạng `YYYY-MM` (dùng cho `accounting-period`, `accounting-summary`, `operating-expenses`).
  String get monthKey => '$year-$_mm';

  /// Khóa kỳ dạng `MM-YYYY` (dùng cho `reports/finance`, `invoices`, `debts`, `fee-schedules`, `expenses`).
  String get periodKey => '$_mm-$year';

  /// Nhãn hiển thị theo ngôn ngữ hiện tại, ví dụ `Tháng 12/2026` hoặc `Month 12/2026`.
  String get displayLabel => PureL10n.pAcctPeriodLabel(_mm, year);

  /// Ngày đầu tháng dạng `YYYY-MM-01`.
  String get fromDateKey => '$year-$_mm-01';

  /// Ngày cuối tháng dạng `YYYY-MM-dd` (luôn <= 31 ngày, hợp lệ với `GET /finance/cashbook`).
  String get toDateKey {
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    return '$year-$_mm-${lastDay.toString().padLeft(2, '0')}';
  }

  AccountingMonth previous() =>
      month == 1 ? AccountingMonth(year: year - 1, month: 12) : AccountingMonth(year: year, month: month - 1);

  AccountingMonth next() =>
      month == 12 ? AccountingMonth(year: year + 1, month: 1) : AccountingMonth(year: year, month: month + 1);

  @override
  List<Object?> get props => [year, month];
}

/// Một mốc lịch sử chốt/mở lại kỳ kế toán.
class PeriodHistoryItem extends Equatable {
  const PeriodHistoryItem({
    required this.action,
    required this.actorName,
    this.at,
    this.reason = '',
    this.revision = 0,
  });

  final String action;
  final String actorName;
  final DateTime? at;
  final String reason;
  final int revision;

  @override
  List<Object?> get props => [action, actorName, at, reason, revision];
}

/// Trạng thái kỳ kế toán (`open` | `closed`) trả từ `GET /finance/accounting-period/:month`.
class AccountingPeriodInfo extends Equatable {
  const AccountingPeriodInfo({
    required this.month,
    required this.status,
    this.revision = 0,
    this.sourceChanged = false,
    this.history = const [],
  });

  final String month;
  final String status;
  final int revision;
  final bool sourceChanged;
  final List<PeriodHistoryItem> history;

  bool get isOpen => status == 'open';
  bool get isClosed => status == 'closed';
  bool get isUnknown => !isOpen && !isClosed;

  @override
  List<Object?> get props => [month, status, revision, sourceChanged, history];
}

/// Lớp học đang hoạt động trong phạm vi tài chính (`GET /finance/classrooms`).
class FinanceClassroom extends Equatable {
  const FinanceClassroom({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Tổng hợp mua sắm trong kỳ cho Kế toán (`GET /finance/procurement-overview`).
class ProcurementOverview extends Equatable {
  const ProcurementOverview({
    required this.period,
    required this.pendingEstimate,
    required this.orderedCommitment,
    required this.requestCount,
    required this.orderCount,
  });

  final String period;
  final int pendingEstimate;
  final int orderedCommitment;
  final int requestCount;
  final int orderCount;

  @override
  List<Object?> get props => [period, pendingEstimate, orderedCommitment, requestCount, orderCount];
}

/// Tỷ lệ thu học phí theo từng lớp (`GET /reports/finance` -> `byClass`).
class ClassFinanceStat extends Equatable {
  const ClassFinanceStat({
    required this.classroomId,
    required this.className,
    required this.totalStudents,
    required this.totalAmount,
    required this.paidAmount,
    required this.paidCount,
  });

  final String classroomId;
  final String className;
  final int totalStudents;
  final int totalAmount;
  final int paidAmount;
  final int paidCount;

  int get remainingAmount => math.max(0, totalAmount - paidAmount);

  double get collectionRate => totalAmount > 0 ? (paidAmount / totalAmount).clamp(0.0, 1.0) : 0.0;

  @override
  List<Object?> get props => [classroomId, className, totalStudents, totalAmount, paidAmount, paidCount];
}

/// Báo cáo học phí theo kỳ (`GET /reports/finance?period=MM-YYYY`).
class FinanceReportSummary extends Equatable {
  const FinanceReportSummary({
    required this.period,
    required this.totalInvoices,
    required this.totalAmount,
    required this.totalPaid,
    required this.totalRemaining,
    required this.paidCount,
    required this.partialCount,
    required this.unpaidCount,
    this.byClass = const [],
  });

  final String period;
  final int totalInvoices;
  final int totalAmount;
  final int totalPaid;
  final int totalRemaining;
  final int paidCount;
  final int partialCount;
  final int unpaidCount;
  final List<ClassFinanceStat> byClass;

  double get collectionRate => totalAmount > 0 ? (totalPaid / totalAmount).clamp(0.0, 1.0) : 0.0;

  @override
  List<Object?> get props => [
    period,
    totalInvoices,
    totalAmount,
    totalPaid,
    totalRemaining,
    paidCount,
    partialCount,
    unpaidCount,
    byClass,
  ];
}
