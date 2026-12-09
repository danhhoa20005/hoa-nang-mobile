import '../../../../core/network/allergy_safety_parser.dart';
import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import 'principal_drilldown_mapper.dart';
import 'principal_operations_mapper.dart';

/// Mapper thuần cho các DTO màn hình Tổng quan Ban Giám hiệu.
abstract final class PrincipalDashboardMapper {
  static ExecutiveSummary executiveSummaryFromJson(JsonMap json) {
    final actor = json.obj('actor') ?? const <String, Object?>{};
    final fin = json.obj('finance');
    final aa = json.obj('approvalsAndAlerts') ?? const <String, Object?>{};
    final fb = aa.obj('feedback') ?? const <String, Object?>{};
    final sec = aa.obj('security') ?? const <String, Object?>{};

    return ExecutiveSummary(
      workspaceMode: json.strOr('workspaceMode', 'principal'),
      selectedMonth: json.strOr('selectedMonth'),
      today: json.strOr('today'),
      actorName: actor.strOr('fullName'),
      actorPositionLabel: actor.strOr('positionLabel', PureL10n.pPrinRolePrincipal()),
      campus: actor.strOr('campus', PureL10n.pPrinMainCampus()),
      students: _studentsFromJson(json.obj('studentsAndAttendance') ?? const <String, Object?>{}),
      hr: _hrFromJson(json.obj('hrAndPayroll') ?? const <String, Object?>{}),
      finance: fin == null ? null : _financeFromJson(fin),
      boarding: _boardingFromJson(json.obj('boardingAndKitchen') ?? const <String, Object?>{}),
      executiveApprovals: aa.objList('executiveApprovals').map(_counterFromJson).toList(growable: false),
      academicCareApprovals: aa.objList('academicCareApprovals').map(_counterFromJson).toList(growable: false),
      pendingFeedbackCount: fb.intOr('pendingCount'),
      monthlyFeedbackCount: fb.intOr('monthlyTotal'),
      openSecurityCount: sec.intOr('openCount'),
      emergencySecurityCount: sec.intOr('emergencyCount'),
    );
  }

  static StudentAttendanceOverview _studentsFromJson(JsonMap st) {
    final blocks = st.obj('blocks');
    return StudentAttendanceOverview(
      totalEnrolled: st.intOr('totalEnrolled'),
      totalClassrooms: st.intOr('totalClassrooms'),
      totalCapacity: st.intOr('totalCapacity'),
      occupancyRate: st.intOr('occupancyRate'),
      attendedToday: st.intOr('attendedToday'),
      presentToday: st.intOr('presentToday'),
      lateToday: st.intOr('lateToday'),
      excusedAbsentToday: st.intOr('excusedAbsentToday'),
      unexcusedAbsentToday: st.intOr('unexcusedAbsentToday'),
      notCheckedInToday: st.intOr('notCheckedInToday'),
      pickedUpToday: st.intOr('pickedUpToday'),
      atSchoolWaitingPickup: st.intOr('atSchoolWaitingPickup'),
      todayAttendanceRate: st.intOr('todayAttendanceRate'),
      classesCompletedAttendance: st.intOr('classesCompletedAttendance'),
      classesWithDailyCare: st.intOr('classesWithDailyCare'),
      nurseryBlock: _blockFromJson(blocks?.obj('nursery')),
      kindergartenBlock: _blockFromJson(blocks?.obj('kindergarten')),
      byClass: st.objList('byClass').map(_classSummaryFromJson).toList(growable: false),
    );
  }

  static AttendanceBlockStat? _blockFromJson(JsonMap? block) {
    if (block == null) return null;
    return AttendanceBlockStat(
      label: block.strOr('label'),
      enrolled: block.intOr('enrolled'),
      attendedToday: block.intOr('attendedToday'),
      rate: block.intOr('rate'),
    );
  }

  static ClassAttendanceSummaryItem _classSummaryFromJson(JsonMap c) => ClassAttendanceSummaryItem(
    classroomId: c.id('classroomId') ?? c.id('_id') ?? '',
    className: c.strOr('className'),
    ageGroup: c.strOr('ageGroup'),
    ageBucket: c.strOr('ageBucket', 'kindergarten'),
    homeroomTeacherName: c.strOr('homeroomTeacherName', PureL10n.pPrinUnassigned()),
    enrolled: c.intOr('enrolled'),
    capacity: c.intOr('capacity'),
    attendedToday: c.intOr('attendedToday'),
    presentToday: c.intOr('presentToday'),
    lateToday: c.intOr('lateToday'),
    absentToday: c.intOr('absentToday'),
    notCheckedInToday: c.intOr('notCheckedInToday'),
    pickedUpToday: c.intOr('pickedUpToday'),
    waitingPickupToday: c.intOr('waitingPickupToday'),
    allergyCount: c.intOr('allergyCount'),
    attendanceRate: c.intOr('attendanceRate'),
    hasDailyCareToday: c.boolOr('hasDailyCareToday'),
  );

  static HrPayrollOverview _hrFromJson(JsonMap hr) {
    final payroll = hr.obj('payroll');
    return HrPayrollOverview(
      totalStaff: hr.intOr('totalStaff'),
      activeStaffCount: hr.intOr('activeStaffCount'),
      onLeaveStaffCount: hr.intOr('onLeaveStaffCount'),
      checkedInStaffToday: hr.intOr('checkedInStaffToday'),
      lateStaffToday: hr.intOr('lateStaffToday'),
      shortageClassCount: hr.intOr('shortageClassCount'),
      missingTeacherTotal: hr.intOr('missingTeacherTotal'),
      pendingLeaveCount: hr.intOr('pendingLeaveCount'),
      teacherShortages: hr
          .objList('teacherShortages')
          .map(PrincipalDrilldownMapper.teacherShortageFromJson)
          .toList(growable: false),
      pendingLeaves: hr
          .objList('pendingLeaves')
          .map(
            (e) => ExecutivePendingLeaveItem(
              id: e.id('_id') ?? '',
              employeeName: e.strOr('employeeName'),
              leaveType: e.strOr('leaveType', 'annual'),
              reason: e.strOr('reason'),
              startDate: e.dateTime('startDate'),
              endDate: e.dateTime('endDate'),
            ),
          )
          .toList(growable: false),
      payrollTotalNet: payroll?.optionalMoney('totalNetSalary'),
      payrollPendingCount: payroll?.intOr('pendingApprovalCount'),
      payrollPendingAmount: payroll?.optionalMoney('pendingApprovalAmount'),
    );
  }

  static BoardingOverview _boardingFromJson(JsonMap boarding) {
    final sample = boarding.obj('sample24h') ?? const <String, Object?>{};
    return BoardingOverview(
      activeMenuName: boarding.strOr('activeMenuName', PureL10n.pPrinNoWeeklyMenuPublished()),
      hasApprovedMenuToday: boarding.boolOr('hasApprovedMenuToday'),
      plannedMealsToday: boarding.intOr('plannedMealsToday'),
      cookedMealsToday: boarding.intOr('cookedMealsToday'),
      deliveredMealsToday: boarding.intOr('deliveredMealsToday'),
      receivedMealsToday: boarding.intOr('receivedMealsToday'),
      mealDiscrepanciesCount: boarding.intOr('mealDiscrepanciesCount'),
      storedSamplesCount: sample.intOr('storedSamplesCount'),
      heldInspectionsCount: sample.intOr('heldInspectionsCount'),
      isSample24hComplete: sample.boolOr('isSample24hComplete'),
      allergyStudentCount: boarding.intOr('allergyStudentCount'),
      nearExpiryCount: boarding.intOr('nearExpiryCount'),
      mealDiscrepancies: boarding.objList('mealDiscrepancies').map(_discrepancyFromJson).toList(growable: false),
      allergyStudents: boarding
          .strictObjList('allergyStudents')
          .map(
            (e) => ExecutiveAllergyStudentItem(
              studentId: AllergySafetyParser.requireStudentId(e, context: 'principal boarding allergy student'),
              studentName:
                  AllergySafetyParser.strictOptionalString(
                    e,
                    'studentName',
                    context: 'principal boarding allergy student',
                  ) ??
                  '',
              className:
                  AllergySafetyParser.strictOptionalString(
                    e,
                    'className',
                    context: 'principal boarding allergy student',
                  ) ??
                  '',
              allergens: AllergySafetyParser.parseStrictAllergenStrings(e, 'allergens', allowObjectElements: true),
            ),
          )
          .toList(growable: false),
      nearExpiryItems: boarding
          .objList('nearExpiryItems')
          .map(PrincipalDrilldownMapper.nearExpiryFromJson)
          .toList(growable: false),
    );
  }

  static FinanceOverview _financeFromJson(JsonMap fin) {
    final cf = fin.obj('cashflow') ?? const <String, Object?>{};
    return FinanceOverview(
      month: fin.strOr('month'),
      period: fin.strOr('period'),
      totalBilled: fin.optionalMoney('totalBilled'),
      totalCollected: fin.optionalMoney('totalCollected'),
      totalRemaining: fin.optionalMoney('totalRemaining'),
      overdueDebt: fin.optionalMoney('overdueDebt'),
      collectionRate: fin.intOr('collectionRate'),
      tuitionIncome: cf.optionalMoney('tuitionIncome'),
      totalOutflow: cf.optionalMoney('totalOutflow'),
      netCashflow: cf.optionalMoney('netCashflow'),
    );
  }

  static ApprovalCounterItem _counterFromJson(JsonMap json) => ApprovalCounterItem(
    key: json.strOr('key'),
    label: json.strOr('label'),
    count: json.intOr('count'),
    amount: json['amount'] == null ? null : json.optionalMoney('amount'),
    description: json.strOr('desc'),
  );

  static PrincipalWorkCounts principalWorkFromJson(JsonMap json) => PrincipalWorkCounts(
    payroll: json.intOr('payroll'),
    leave: json.intOr('leave'),
    refunds: json.intOr('refunds'),
    operatingExpenses: json.intOr('operatingExpenses'),
    profileChanges: json.intOr('profileChanges'),
    parentFeedback: json.intOr('parentFeedback'),
  );

  static PrincipalAlerts principalAlertsFromJson(JsonMap json) {
    final teacher = json.obj('teacherAlerts') ?? const <String, Object?>{};
    final pickup = json.obj('pickupAlerts') ?? const <String, Object?>{};
    final security = json.obj('securityAlerts') ?? const <String, Object?>{};
    final kitchen = json.obj('kitchenAlerts') ?? const <String, Object?>{};
    final overdue = json.obj('overdueAlerts') ?? const <String, Object?>{};

    return PrincipalAlerts(
      date: json.strOr('date'),
      teacherShortageCount: teacher.intOr('shortageCount'),
      missingTeacherTotal: teacher.intOr('missingTeacherTotal'),
      uncoveredShiftsCount: teacher.intOr('uncoveredShiftsCount'),
      totalAtSchool: pickup.intOr('totalAtSchool'),
      openSecurityIncidents: security.intOr('openCount'),
      emergencySecurityIncidents: security.intOr('emergencyCount'),
      unacknowledgedSecurityIncidents: security.intOr('unacknowledgedCount'),
      nearExpiryCount: kitchen.intOr('nearExpiryCount'),
      mealDiscrepanciesCount: kitchen.intOr('mealDiscrepanciesCount'),
      heldInspectionsCount: kitchen.intOr('heldInspectionsCount'),
      pendingKitchenRequestsCount: kitchen.intOr('pendingRequestsCount'),
      overdueItems: overdue.objList('items').map(_overdueFromJson).toList(growable: false),
      teacherShortages: teacher
          .objList('shortages')
          .map(PrincipalDrilldownMapper.teacherShortageFromJson)
          .toList(growable: false),
      uncoveredDuties: teacher
          .objList('uncoveredDuties')
          .map(PrincipalDrilldownMapper.uncoveredDutyFromJson)
          .toList(growable: false),
      pickupClasses: pickup.objList('classes').map(_pickupClassFromJson).toList(growable: false),
      securityIncidents: security
          .objList('incidents')
          .map(PrincipalOperationsMapper.securityIncidentFromJson)
          .toList(growable: false),
      nearExpiryItems: kitchen
          .objList('nearExpiryItems')
          .map(PrincipalDrilldownMapper.nearExpiryFromJson)
          .toList(growable: false),
      mealDiscrepancies: kitchen.objList('mealDiscrepancies').map(_discrepancyFromJson).toList(growable: false),
      heldInspections: kitchen.objList('heldInspections').map(_heldInspectionFromJson).toList(growable: false),
      pendingKitchenRequests: kitchen
          .objList('pendingRequests')
          .map(_pendingKitchenReqFromJson)
          .toList(growable: false),
      menuWarnings: kitchen
          .objList('menuWarnings')
          .map(PrincipalDrilldownMapper.menuWarningFromJson)
          .toList(growable: false),
    );
  }

  static PickupClassAlert _pickupClassFromJson(JsonMap c) => PickupClassAlert(
    classroomId: c.id('classroomId') ?? '',
    className: c.strOr('className'),
    totalEnrolled: c.intOr('totalEnrolled'),
    notArrived: c.intOr('notArrived'),
    atSchool: c.intOr('atSchool'),
    pickedUp: c.intOr('pickedUp'),
    absent: c.intOr('absent'),
    waitingStudentNames: c
        .objList('waitingStudents')
        .map((s) => s.strOr('studentName'))
        .where((name) => name.isNotEmpty)
        .toList(growable: false),
  );

  static KitchenDiscrepancyAlert _discrepancyFromJson(JsonMap e) => KitchenDiscrepancyAlert(
    classroomId: e.id('classroomId') ?? '',
    className: e.strOr('className', PureL10n.pPrinFallbackClass()),
    type: e.strOr('type', 'discrepancy'),
    message: e.strOr('message'),
  );

  static KitchenHeldInspectionAlert _heldInspectionFromJson(JsonMap e) => KitchenHeldInspectionAlert(
    id: e.id('_id') ?? '',
    mealType: e.strOr('mealType'),
    mealDateKey: e.strOr('mealDateKey'),
    stage: e.strOr('stage', 'held'),
    inspectorName: e.strOr('inspectorName'),
  );

  static KitchenPendingRequestAlert _pendingKitchenReqFromJson(JsonMap e) => KitchenPendingRequestAlert(
    id: e.id('_id') ?? '',
    requestType: e.strOr('requestType'),
    title: e.strOr('title'),
    priority: e.strOr('priority', 'medium'),
    createdAt: e.dateTime('createdAt'),
  );

  static OverdueAlertItem _overdueFromJson(JsonMap e) => OverdueAlertItem(
    id: e.id('id') ?? e.id('_id') ?? '',
    type: e.strOr('type'),
    typeLabel: e.strOr('typeLabel'),
    title: e.strOr('title'),
    daysOverdue: e.intOr('daysOverdue'),
    createdAt: e.dateTime('createdAt'),
    dueDate: e.dateTime('dueDate'),
  );

  static EmergencyModeInfo? emergencyModeFromBody(Object? body) {
    final map = requireMap(body);
    final data = map['data'];
    if (data == null || data is! JsonMap) return null;
    final id = data.id('_id') ?? data.id('id') ?? '';
    if (id.isEmpty) return null;
    return EmergencyModeInfo(
      id: id,
      level: data.strOr('level', 'security'),
      title: data.strOr('title', PureL10n.pPrinEmergencyMode()),
      instructions: data.strOr('instructions'),
      status: data.strOr('status', 'active'),
      activatedByName: data.strOr('activatedByName'),
      activatedAt: data.dateTime('activatedAt'),
    );
  }
}
