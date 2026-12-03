import 'package:equatable/equatable.dart';

export 'principal_academic_report_entities.dart';

/// Báo cáo tổng hợp kế toán tháng (`GET /reports/accounting-summary?month=YYYY-MM`).
class AccountingSummaryReport extends Equatable {
  const AccountingSummaryReport({
    required this.month,
    required this.period,
    required this.invoiceCount,
    required this.billed,
    required this.paidToDate,
    required this.remaining,
    required this.overdue,
    required this.payrollCount,
    required this.payrollTotalNet,
    required this.tuitionIncome,
    required this.payrollOutflow,
    required this.operatingOutflow,
    required this.purchaseOutflow,
    required this.refundOutflow,
    required this.recordedNet,
    this.byClass = const [],
  });

  final String month;
  final String period;
  final int invoiceCount;
  final int billed;
  final int paidToDate;
  final int remaining;
  final int overdue;
  final int payrollCount;
  final int payrollTotalNet;
  final int tuitionIncome;
  final int payrollOutflow;
  final int operatingOutflow;
  final int purchaseOutflow;
  final int refundOutflow;
  final int recordedNet;
  final List<ClassFinanceBreakdown> byClass;

  @override
  List<Object?> get props => [
    month,
    period,
    invoiceCount,
    billed,
    paidToDate,
    remaining,
    overdue,
    payrollCount,
    payrollTotalNet,
    tuitionIncome,
    payrollOutflow,
    operatingOutflow,
    purchaseOutflow,
    refundOutflow,
    recordedNet,
    byClass,
  ];
}

/// Doanh thu / công nợ học phí theo từng lớp.
class ClassFinanceBreakdown extends Equatable {
  const ClassFinanceBreakdown({
    required this.className,
    required this.invoices,
    required this.billed,
    required this.paidToDate,
    required this.remaining,
  });

  final String className;
  final int invoices;
  final int billed;
  final int paidToDate;
  final int remaining;

  @override
  List<Object?> get props => [className, invoices, billed, paidToDate, remaining];
}

/// Báo cáo học phí theo kỳ (`GET /reports/finance?period=MM-YYYY`).
class FinancePeriodReport extends Equatable {
  const FinancePeriodReport({
    required this.period,
    required this.totalInvoices,
    required this.totalAmount,
    required this.totalPaid,
    required this.totalRemaining,
    required this.paidCount,
    required this.partialCount,
    required this.unpaidCount,
  });

  final String period;
  final int totalInvoices;
  final int totalAmount;
  final int totalPaid;
  final int totalRemaining;
  final int paidCount;
  final int partialCount;
  final int unpaidCount;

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
  ];
}

/// Báo cáo tổng hợp an ninh cổng (`GET /guard/reports`).
class GuardSummaryReport extends Equatable {
  const GuardSummaryReport({
    required this.startDate,
    required this.endDate,
    required this.arrivals,
    required this.departures,
    required this.pickups,
    required this.otpPickups,
    required this.visitors,
    required this.deliveries,
    required this.incidents,
    required this.emergencyIncidents,
    required this.handovers,
  });

  final String startDate;
  final String endDate;
  final int arrivals;
  final int departures;
  final int pickups;
  final int otpPickups;
  final int visitors;
  final int deliveries;
  final int incidents;
  final int emergencyIncidents;
  final int handovers;

  @override
  List<Object?> get props => [
    startDate,
    endDate,
    arrivals,
    departures,
    pickups,
    otpPickups,
    visitors,
    deliveries,
    incidents,
    emergencyIncidents,
    handovers,
  ];
}

/// Bản ghi nhật ký kiểm toán nhân sự (`GET /hr/audit`).
class HrAuditEntry extends Equatable {
  const HrAuditEntry({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.category,
    required this.source,
    this.reason = '',
    this.occurredAt,
  });

  final String id;
  final String actorName;
  final String actorRole;
  final String action;
  final String category;
  final String source;
  final String reason;
  final DateTime? occurredAt;

  @override
  List<Object?> get props => [id, actorName, actorRole, action, category, source, reason, occurredAt];
}
