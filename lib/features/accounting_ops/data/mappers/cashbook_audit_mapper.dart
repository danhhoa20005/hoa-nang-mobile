import '../../../../core/network/api_response.dart';
import '../../domain/entities/cashbook_audit_entities.dart';

/// Mapper DTO → Domain cho sổ quỹ, đối soát cuối ngày và nhật ký kiểm toán lương.
///
/// SECURITY (HN-014): Mọi trường số tiền dùng `requireMoney`/`optionalMoney`.
abstract final class CashbookAuditMapper {
  static CashMethodTotals methodTotalsFromJson(JsonMap? json) {
    if (json == null) return CashMethodTotals.empty;
    return CashMethodTotals(
      cashIn: json.optionalMoney('cashIn'),
      cashOut: json.optionalMoney('cashOut'),
      bankIn: json.optionalMoney('bankIn'),
      bankOut: json.optionalMoney('bankOut'),
      walletIn: json.optionalMoney('walletIn'),
      walletOut: json.optionalMoney('walletOut'),
      unknownAmount: json.optionalMoney('unknownAmount'),
      issues: json.intOr('issues'),
      count: json.intOr('count'),
    );
  }

  static CashbookLedgerEntry entryFromJson(JsonMap json) => CashbookLedgerEntry(
    id: json.str('id') ?? json.strOr('_id'),
    source: json.strOr('source'),
    direction: json.strOr('direction', 'in'),
    paidAt: json.dateTime('paidAt'),
    amount: json.requireMoney('amount'),
    method: json.strOr('method', 'cash'),
    reference: json.strOr('reference'),
    documentNumber: json.strOr('documentNumber'),
    party: json.strOr('party'),
    period: json.strOr('period'),
    category: json.strOr('category'),
    issue: json.strOr('issue'),
  );

  static DailyReconciliationHistoryEntry reconciliationHistoryFromJson(JsonMap json) => DailyReconciliationHistoryEntry(
    revision: json.intOr('revision', 1),
    actual: methodTotalsFromJson(json.obj('actual')),
    bookSnapshot: methodTotalsFromJson(json.obj('bookSnapshot')),
    evidenceReference: json.strOr('evidenceReference'),
    note: json.strOr('note'),
    changedByName: json.strOr('changedByName'),
    changedAt: json.dateTime('changedAt'),
    changeReason: json.strOr('changeReason'),
  );

  static DailyReconciliationInfo reconciliationFromJson(JsonMap json) => DailyReconciliationInfo(
    id: json.str('_id') ?? json.strOr('id'),
    actual: methodTotalsFromJson(json.obj('actual')),
    bookSnapshot: methodTotalsFromJson(json.obj('bookSnapshot')),
    evidenceReference: json.strOr('evidenceReference'),
    note: json.strOr('note'),
    revision: json.intOr('revision', 1),
    recordedByName: json.strOr('recordedByName'),
    updatedAt: json.dateTime('updatedAt'),
    status: json.strOr('status', 'not_recorded'),
    history: json.objList('history').map(reconciliationHistoryFromJson).toList(growable: false),
  );

  static CashbookDaySummary daySummaryFromJson(JsonMap json) {
    final reconMap = json.obj('reconciliation');
    return CashbookDaySummary(
      workDate: json.strOr('workDate'),
      totals: methodTotalsFromJson(json),
      reconciliation: reconMap == null ? null : reconciliationFromJson(reconMap),
    );
  }

  static CashbookSnapshot cashbookSnapshotFromJson(JsonMap root) {
    final entries = root.objList('data').map(entryFromJson).toList(growable: false);
    final daily = root.objList('daily').map(daySummaryFromJson).toList(growable: false);
    final overall = methodTotalsFromJson(root.obj('overall'));
    final pagination = root.obj('pagination');
    final page = pagination?.intOr('page', 1) ?? 1;
    final totalPages = pagination?.intOr('totalPages', 1) ?? 1;
    return CashbookSnapshot(
      entries: entries,
      daily: daily,
      overall: overall,
      totalEntries: pagination?.intOr('total') ?? entries.length,
      page: page < 1 ? 1 : page,
      totalPages: totalPages < 1 ? 1 : totalPages,
    );
  }

  static PayrollAuditLogEntry auditEntryFromJson(JsonMap json) => PayrollAuditLogEntry(
    id: json.str('_id') ?? json.strOr('id'),
    source: json.strOr('source'),
    occurredAt: json.dateTime('occurredAt'),
    category: json.strOr('category', 'payroll'),
    operation: json.strOr('operation'),
    actorName: json.strOr('actorName'),
    actorRole: json.strOr('actorRole'),
    action: json.strOr('action'),
    targetType: json.strOr('targetType'),
    targetId: json.id('targetId') ?? '',
    reason: json.strOr('reason'),
    result: json.strOr('result', 'unknown'),
    changes: json.strList('changes'),
  );

  static List<PayrollAuditLogEntry> auditListFromJson(JsonMap data) =>
      data.objList('rows').map(auditEntryFromJson).toList(growable: false);

  static PayrollAuditPageData auditPageFromJson(JsonMap data) {
    final items = auditListFromJson(data);
    final page = data.intOr('page', 1);
    final pageSize = data.intOr('pageSize', 10);
    return PayrollAuditPageData(
      items: items,
      page: page < 1 ? 1 : page,
      pageSize: pageSize < 1 ? 10 : pageSize,
      total: data.intOr('total', items.length),
    );
  }
}
