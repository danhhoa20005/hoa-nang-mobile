import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';

/// Mapper thuần cho các báo cáo drill-down Tài chính, Bếp/Kho, Báo cáo lưu trữ & Chỉ đạo đã gửi (`PR10`, `PR11`, `PR13`, `PR15`).
abstract final class PrincipalModuleDrilldownMapper {
  static double _doubleOf(Object? raw) {
    if (raw == null) return 0;
    if (raw is num) {
      if (!raw.isFinite || raw < 0) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid non-negative inventory quantity'));
      }
      return raw.toDouble();
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return 0;
      final parsed = double.tryParse(trimmed);
      if (parsed == null || !parsed.isFinite || parsed < 0) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid non-negative inventory quantity'));
      }
      return parsed;
    }
    throw const AppException(MalformedResponseFailure(message: 'Invalid non-negative inventory quantity'));
  }

  static FinanceDebtsReport financeDebtsFromBody(Object? body) {
    final map = requireMap(body);
    final summary = map.obj('summary') ?? const <String, Object?>{};
    final rows = requireDataList(body).map(_debtItemFromJson).toList(growable: false);
    return FinanceDebtsReport(
      totalInvoices: summary.intOr('invoices', rows.length),
      totalDebt: summary.optionalNonNegativeMoney('totalDebt'),
      overdueDebt: summary.optionalNonNegativeMoney('overdueDebt'),
      items: rows,
    );
  }

  static FinanceDebtItem _debtItemFromJson(JsonMap e) => FinanceDebtItem(
    id: e.id('_id') ?? '',
    studentName: e.strOr('studentName', PureL10n.pPrinFallbackStudent()),
    className: e.strOr('className'),
    period: e.strOr('period'),
    totalAmount: e.optionalNonNegativeMoney('totalAmount'),
    paidAmount: e.optionalNonNegativeMoney('paidAmount'),
    remainingAmount: e.optionalNonNegativeMoney('remainingAmount'),
    status: e.strOr('status', 'unpaid'),
    overdue: e.boolOr('overdue'),
    dueDate: e.dateTime('dueDate'),
  );

  static MealServingOperationItem servingOperationFromJson(JsonMap e) => MealServingOperationItem(
    id: e.id('_id') ?? '',
    classroomId: e.id('classroomId') ?? '',
    dateKey: e.strOr('dateKey'),
    plannedAtCook: e.intOr('plannedAtCook'),
    cookedCount: e.intOr('cookedCount'),
    deliveredCount: e.integer('deliveredCount'),
    receivedCount: e.integer('receivedCount'),
    deliveredAt: e.dateTime('deliveredAt'),
    receivedAt: e.dateTime('receivedAt'),
  );

  static KitchenReconciliationReport reconciliationFromJson(JsonMap json) {
    final totals = json.obj('totals') ?? const <String, Object?>{};
    return KitchenReconciliationReport(
      dateKey: json.strOr('dateKey'),
      plannedTotal: totals.intOr('planned'),
      cookedTotal: totals.intOr('cooked'),
      deliveredTotal: totals.intOr('delivered'),
      receivedTotal: totals.intOr('received'),
      hasVariance: json.boolOr('hasVariance'),
      isClosed: json.obj('closing') != null,
      rows: json.objList('rows').map(_reconciliationRowFromJson).toList(growable: false),
      safety: json.objList('safety').map(_safetyStatusFromJson).toList(growable: false),
      blockers: json.strList('blockers'),
    );
  }

  static KitchenReconciliationRow _reconciliationRowFromJson(JsonMap r) => KitchenReconciliationRow(
    classroomId: r.id('classroomId') ?? '',
    className: r.strOr('className'),
    planned: r.intOr('planned'),
    unmarked: r.intOr('unmarked'),
    cooked: r.integer('cooked'),
    delivered: r.integer('delivered'),
    received: r.integer('received'),
  );

  static KitchenSafetyStatusItem _safetyStatusFromJson(JsonMap s) => KitchenSafetyStatusItem(
    mealType: s.strOr('mealType'),
    dishes: s.intOr('dishes'),
    ready: s.boolOr('ready'),
    allergyConflicts: s.intOr('allergyConflicts'),
  );

  static InventoryAlertsReport inventoryAlertsFromJson(JsonMap json) => InventoryAlertsReport(
    expiredItems: json.objList('expiredItems').map(_expiryItemFromJson).toList(growable: false),
    expiringItems: json.objList('expiringItems').map(_expiryItemFromJson).toList(growable: false),
    lowStockAlerts: json.objList('lowStockAlerts').map(_lowStockFromJson).toList(growable: false),
  );

  static InventoryExpiryAlertItem _expiryItemFromJson(JsonMap e) {
    final ing = e.obj('ingredientId');
    return InventoryExpiryAlertItem(
      id: e.id('_id') ?? '',
      ingredientName: e.strOr('ingredientName', ing?.strOr('name') ?? PureL10n.pPrinFallbackIngredient()),
      quantity: _doubleOf(e['quantity']),
      unit: e.strOr('unit', ing?.strOr('unit') ?? ''),
      lotNumber: e.strOr('lotNumber', e.strOr('batchNumber')),
      expiryDate: e.dateTime('expiryDate'),
    );
  }

  static InventoryLowStockItem _lowStockFromJson(JsonMap e) => InventoryLowStockItem(
    ingredientId: e.id('ingredientId') ?? '',
    name: e.strOr('name', PureL10n.pPrinFallbackIngredient()),
    code: e.strOr('code'),
    unit: e.strOr('unit'),
    currentStock: _doubleOf(e['currentStock']),
    minStockAlert: _doubleOf(e['minStockAlert']),
  );

  static SavedReportSummary savedReportSummaryFromJson(JsonMap json) => SavedReportSummary(
    id: json.id('_id') ?? '',
    reportType: json.strOr('reportType'),
    period: json.strOr('period'),
    periodValue: json.strOr('periodValue'),
    generatedByName: json.strOr('generatedByName', PureL10n.pPrinRoleSystem()),
    status: json.strOr('status', 'draft'),
    note: json.strOr('note'),
    generatedAt: json.dateTime('generatedAt') ?? json.dateTime('createdAt'),
  );

  static SavedReportDetail savedReportDetailFromJson(JsonMap json) {
    final summary = savedReportSummaryFromJson(json);
    final rawData = json['data'];
    final metrics = <String, String>{};
    if (rawData is Map<String, Object?>) {
      _flattenMetrics(rawData, '', metrics);
    }
    return SavedReportDetail(summary: summary, metrics: Map.unmodifiable(metrics));
  }

  static void _flattenMetrics(Map<String, Object?> source, String prefix, Map<String, String> out) {
    for (final entry in source.entries) {
      if (out.length >= 40) return;
      final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
      final val = entry.value;
      if (val == null) continue;
      if (val is Map<String, Object?> && prefix.isEmpty) {
        _flattenMetrics(val, key, out);
      } else if (val is List) {
        out[key] = PureL10n.pPrinItemCount(val.length);
      } else {
        out[key] = val.toString();
      }
    }
  }

  static List<SentInternalDirective> sentDirectivesFromJson(JsonMap data) =>
      data.objList('announcements').map(_directiveFromJson).toList(growable: false);

  static SentInternalDirective _directiveFromJson(JsonMap e) => SentInternalDirective(
    id: e.id('_id') ?? '',
    category: e.strOr('category', 'general'),
    priority: e.strOr('priority', 'normal'),
    title: e.strOr('title'),
    message: e.strOr('message'),
    targetRoles: e.strList('targetRoles'),
    recipientCount: e.strList('recipientIds').length,
    location: e.strOr('location'),
    eventAt: e.dateTime('eventAt'),
    createdAt: e.dateTime('createdAt'),
  );

  static DirectiveReceiptsReport directiveReceiptsFromJson(JsonMap data) {
    final ann = data.obj('announcement') ?? const <String, Object?>{};
    return DirectiveReceiptsReport(
      announcementId: ann.id('_id') ?? '',
      title: ann.strOr('title'),
      total: data.intOr('total'),
      readCount: data.intOr('readCount'),
      unreadCount: data.intOr('unreadCount'),
      readPercent: data.intOr('readPercent'),
      recipients: data
          .objList('recipients')
          .map(
            (r) => DirectiveRecipientReceipt(
              userId: r.id('userId') ?? '',
              fullName: r.strOr('fullName', PureL10n.pPrinFallbackStaff()),
              role: r.strOr('role'),
              isRead: r.boolOr('isRead'),
              readAt: r.dateTime('readAt'),
            ),
          )
          .toList(growable: false),
    );
  }
}
