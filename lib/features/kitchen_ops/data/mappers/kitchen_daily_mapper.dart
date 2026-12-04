import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import 'kitchen_json_helpers.dart';

/// Mapper cho lớp bếp, kế hoạch suất ăn ngày, vận hành suất ăn, đối soát và dị ứng.
abstract final class KitchenDailyMapper {
  static List<KitchenClassroomSummary> classrooms(Object? body) =>
      requireDataList(body).map(classroom).toList(growable: false);

  static KitchenClassroomSummary classroom(JsonMap json) => KitchenClassroomSummary(
    id: json.id('_id') ?? json.strOr('id'),
    name: json.strOr('name', json.strOr('fullName', PureL10n.pKitchUnknown())),
    ageGroup: json.strOr('ageGroup'),
    schoolYear: json.strOr('schoolYear'),
    status: json.strOr('status', 'active'),
  );

  static DailyServingPlan dailyServingPlan(Object? body) {
    final data = requireDataMap(body);
    return DailyServingPlan(
      dateKey: data.strOr('dateKey'),
      totalEnrolledStudents: data.intOr('totalEnrolledStudents'),
      totalStudentsPresent: data.intOr('totalStudentsPresent'),
      totalAbsentStudents: data.intOr('totalAbsentStudents'),
      totalUnmarkedStudents: data.intOr('totalUnmarkedStudents'),
      totalRecommendedServings: data.intOr('totalRecommendedServings'),
      classBreakdown: data.objList('classBreakdown').map(_classroomPlan).toList(growable: false),
    );
  }

  static ClassroomServingPlan _classroomPlan(JsonMap json) => ClassroomServingPlan(
    classroomId: json.id('classroomId') ?? '',
    className: json.strOr('className', PureL10n.pKitchUnknown()),
    totalEnrolledStudents: json.intOr('totalEnrolledStudents'),
    actualPresentStudents: json.intOr('actualPresentStudents'),
    lateStudents: json.intOr('lateStudents'),
    absentCount: json.intOr('absentCount'),
    unmarkedCount: json.intOr('unmarkedCount'),
    recommendedServings: json.intOr('recommendedServings'),
    attendanceComplete: json.boolOr('attendanceComplete', json.intOr('unmarkedCount') == 0),
    presentStudentIds: json.strList('presentStudentIds'),
  );

  static List<MealServingOperation> servingOperations(Object? body) =>
      requireDataList(body).map(servingOperation).toList(growable: false);

  static MealServingOperation servingOperation(JsonMap json) => MealServingOperation(
    id: json.id('_id') ?? '',
    dateKey: json.strOr('dateKey'),
    classroomId: json.id('classroomId') ?? '',
    plannedAtCook: json.intOr('plannedAtCook'),
    cookedCount: json.intOr('cookedCount'),
    deliveredCount: json.integer('deliveredCount'),
    receivedCount: json.integer('receivedCount'),
    deliveredAt: json.dateTime('deliveredAt'),
    receivedAt: json.dateTime('receivedAt'),
    history: json
        .objList('history')
        .map(
          (h) => MealServingHistoryItem(
            action: h.strOr('action'),
            count: h.intOr('count'),
            note: h.strOr('note'),
            at: h.dateTime('at'),
          ),
        )
        .toList(growable: false),
  );

  static KitchenReconciliationReport reconciliation(Object? body) {
    final data = requireDataMap(body);
    final totals = data.obj('totals');
    final closingJson = data.obj('closing');
    return KitchenReconciliationReport(
      dateKey: data.strOr('dateKey'),
      rows: data.objList('rows').map(_reconciliationRow).toList(growable: false),
      stockMovements: data.objList('stockMovements').map(_stockMovement).toList(growable: false),
      safety: data.objList('safety').map(_reconciliationSafety).toList(growable: false),
      blockers: data.strList('blockers'),
      hasVariance: data.boolOr('hasVariance'),
      totalPlanned: totals?.intOr('planned') ?? 0,
      totalCooked: totals?.intOr('cooked') ?? 0,
      totalDelivered: totals?.intOr('delivered') ?? 0,
      totalReceived: totals?.intOr('received') ?? 0,
      closing: closingJson == null ? null : dayClosing(closingJson),
    );
  }

  static ReconciliationRow _reconciliationRow(JsonMap json) => ReconciliationRow(
    classroomId: json.id('classroomId') ?? '',
    className: json.strOr('className', PureL10n.pKitchUnknown()),
    planned: json.intOr('planned'),
    unmarked: json.intOr('unmarked'),
    cooked: json.integer('cooked'),
    delivered: json.integer('delivered'),
    received: json.integer('received'),
    cookedAt: json.dateTime('cookedAt'),
    deliveredAt: json.dateTime('deliveredAt'),
    receivedAt: json.dateTime('receivedAt'),
    notes: json
        .objList('notes')
        .map((n) => ReconciliationNoteItem(action: n.strOr('action'), note: n.strOr('note')))
        .where((n) => n.note.isNotEmpty)
        .toList(growable: false),
  );

  static ReconciliationStockMovement _stockMovement(JsonMap json) => ReconciliationStockMovement(
    ingredientId: json.id('ingredientId') ?? '',
    ingredientName: json.strOr('ingredientName'),
    unit: json.strOr('unit'),
    exported: json.doubleOr('exported'),
    returned: json.doubleOr('returned'),
    spoiled: json.doubleOr('spoiled'),
    adjusted: json.doubleOr('adjusted'),
  );

  static ReconciliationSafetyStatus _reconciliationSafety(JsonMap json) => ReconciliationSafetyStatus(
    mealType: json.strOr('mealType'),
    dishes: json.intOr('dishes'),
    ready: json.boolOr('ready'),
    allergyConflicts: json.intOr('allergyConflicts'),
  );

  static KitchenDayClosing dayClosing(JsonMap json) => KitchenDayClosing(
    id: json.id('_id') ?? '',
    dateKey: json.strOr('dateKey'),
    note: json.strOr('note'),
    leftoverCookedCount: json.intOr('leftoverCookedCount'),
    disposedCookedCount: json.intOr('disposedCookedCount'),
    closedAt: json.dateTime('createdAt'),
  );

  static ClassroomAllergySummary dietaryAlerts(String classroomId, Object? body) {
    final root = requireMap(body);
    final alerts = root.objList('data').map(_studentDietaryAlert).toList(growable: false);
    return ClassroomAllergySummary(
      classroomId: classroomId,
      classroomName: root.strOr('classroomName'),
      count: root.intOr('count', alerts.length),
      blockedAllergens: root.strList('blockedAllergens'),
      alerts: alerts,
    );
  }

  static KitchenDietaryAlert _studentDietaryAlert(JsonMap json) => KitchenDietaryAlert(
    studentId: json.id('studentId') ?? json.id('_id') ?? '',
    studentName: json.strOr('studentName'),
    allergies: json
        .objList('allergies')
        .map(
          (a) => KitchenAllergyItem(
            allergen: a.strOr('allergen'),
            severity: a.strOr('severity', 'moderate'),
            note: a.strOr('note'),
          ),
        )
        .where((a) => a.allergen.isNotEmpty)
        .toList(growable: false),
    medicalReviewRequired: json.boolOr('medicalReviewRequired'),
    medicalNote: json.strOr('medicalNote'),
  );
}
