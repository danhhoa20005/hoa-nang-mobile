import '../../../../core/network/api_response.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';

/// Mapper DTO → Domain cho tổng quan tài chính, kỳ kế toán, lớp học và mua sắm.
abstract final class AccountingOverviewMapper {
  static AccountingPeriodInfo periodFromJson(JsonMap json) {
    return AccountingPeriodInfo(
      month: json.strOr('month'),
      status: json.strOr('status', 'unknown'),
      revision: json.intOr('revision'),
      sourceChanged: json.boolOr('sourceChanged'),
      history: json.objList('history').map(_historyFromJson).toList(growable: false),
    );
  }

  static PeriodHistoryItem _historyFromJson(JsonMap json) => PeriodHistoryItem(
    action: json.strOr('action'),
    actorName: json.strOr('actorName'),
    at: json.dateTime('at'),
    reason: json.strOr('reason'),
    revision: json.intOr('revision'),
  );

  static FinanceClassroom classroomFromJson(JsonMap json) =>
      FinanceClassroom(id: json.str('_id') ?? json.strOr('id'), name: json.strOr('name'));

  static ProcurementOverview procurementOverviewFromJson(JsonMap json) {
    final requests = json.objList('requests');
    final orders = json.objList('orders');
    return ProcurementOverview(
      period: json.strOr('period'),
      pendingEstimate: json.optionalMoney('pendingEstimate'),
      orderedCommitment: json.optionalMoney('orderedCommitment'),
      requestCount: requests.length,
      orderCount: orders.length,
    );
  }

  static FinanceReportSummary financeReportFromJson(JsonMap json) {
    final counts = json.obj('statusCounts');
    return FinanceReportSummary(
      period: json.strOr('period'),
      totalInvoices: json.intOr('totalInvoices'),
      totalAmount: json.optionalMoney('totalAmount'),
      totalPaid: json.optionalMoney('totalPaid'),
      totalRemaining: json.optionalMoney('totalRemaining'),
      paidCount: counts?.intOr('paid') ?? 0,
      partialCount: counts?.intOr('partial') ?? 0,
      unpaidCount: counts?.intOr('unpaid') ?? 0,
      byClass: json.objList('byClass').map(_classStatFromJson).toList(growable: false),
    );
  }

  static ClassFinanceStat _classStatFromJson(JsonMap json) => ClassFinanceStat(
    classroomId: json.id('_id') ?? json.id('classroomId') ?? '',
    className: json.strOr('className'),
    totalStudents: json.intOr('totalStudents'),
    totalAmount: json.requireMoney('totalAmount'),
    paidAmount: json.optionalMoney('paidAmount'),
    paidCount: json.intOr('paidCount'),
  );

  static AccountingSummaryReport accountingSummaryFromJson(JsonMap json) {
    final inv = json.obj('invoicePeriod');
    final pay = json.obj('payrollPeriod');
    final flow = json.obj('cashFlow');
    final recon = flow?.obj('reconciliation');
    return AccountingSummaryReport(
      month: json.strOr('month'),
      period: json.strOr('period'),
      billed: inv?.optionalMoney('billed') ?? 0,
      paidToDate: inv?.optionalMoney('paidToDate') ?? 0,
      remaining: inv?.optionalMoney('remaining') ?? 0,
      overdue: inv?.optionalMoney('overdue') ?? 0,
      payrollCount: pay?.intOr('count') ?? 0,
      payrollTotalNet: pay?.optionalMoney('totalNet') ?? 0,
      tuitionIncome: flow?.optionalMoney('tuitionIncome') ?? 0,
      tuitionRefundOutflow: flow?.optionalMoney('tuitionRefundOutflow') ?? 0,
      purchaseOutflow: flow?.optionalMoney('purchaseOutflow') ?? 0,
      operatingOutflow: flow?.optionalMoney('operatingOutflow') ?? 0,
      payrollOutflow: flow?.optionalMoney('payrollOutflow') ?? 0,
      recordedNet: flow?.optionalMoney('recordedNet') ?? 0,
      reconciliationMatched: recon?.intOr('matched') ?? 0,
      reconciliationDifference: recon?.intOr('difference') ?? 0,
      reconciliationNotRecorded: recon?.intOr('not_recorded') ?? 0,
    );
  }
}
