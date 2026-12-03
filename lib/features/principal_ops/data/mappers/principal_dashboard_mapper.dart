import '../../../../core/network/api_response.dart';
import '../../domain/entities/principal_dashboard_entities.dart';

/// Mapper thuần cho các DTO màn hình Tổng quan Ban Giám hiệu.
abstract final class PrincipalDashboardMapper {
  static ExecutiveSummary executiveSummaryFromJson(JsonMap json) {
    final actor = json.obj('actor') ?? const <String, Object?>{};
    final st = json.obj('studentsAndAttendance') ?? const <String, Object?>{};
    final hr = json.obj('hrAndPayroll') ?? const <String, Object?>{};
    final payroll = hr.obj('payroll');
    final fin = json.obj('finance');
    final boarding = json.obj('boardingAndKitchen') ?? const <String, Object?>{};
    final sample = boarding.obj('sample24h') ?? const <String, Object?>{};
    final aa = json.obj('approvalsAndAlerts') ?? const <String, Object?>{};
    final fb = aa.obj('feedback') ?? const <String, Object?>{};
    final sec = aa.obj('security') ?? const <String, Object?>{};

    return ExecutiveSummary(
      workspaceMode: json.strOr('workspaceMode', 'principal'),
      selectedMonth: json.strOr('selectedMonth'),
      today: json.strOr('today'),
      actorName: actor.strOr('fullName'),
      actorPositionLabel: actor.strOr('positionLabel', 'Ban Giám hiệu'),
      campus: actor.strOr('campus', 'Cơ sở chính'),
      students: StudentAttendanceOverview(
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
      ),
      hr: HrPayrollOverview(
        totalStaff: hr.intOr('totalStaff'),
        activeStaffCount: hr.intOr('activeStaffCount'),
        checkedInStaffToday: hr.intOr('checkedInStaffToday'),
        lateStaffToday: hr.intOr('lateStaffToday'),
        shortageClassCount: hr.intOr('shortageClassCount'),
        missingTeacherTotal: hr.intOr('missingTeacherTotal'),
        pendingLeaveCount: hr.intOr('pendingLeaveCount'),
        payrollTotalNet: payroll?.optionalMoney('totalNetSalary'),
        payrollPendingCount: payroll?.intOr('pendingApprovalCount'),
        payrollPendingAmount: payroll?.optionalMoney('pendingApprovalAmount'),
      ),
      finance: fin == null ? null : _financeFromJson(fin),
      boarding: BoardingOverview(
        activeMenuName: boarding.strOr('activeMenuName', 'Chưa công bố thực đơn tuần này'),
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
      ),
      executiveApprovals: aa.objList('executiveApprovals').map(_counterFromJson).toList(growable: false),
      academicCareApprovals: aa.objList('academicCareApprovals').map(_counterFromJson).toList(growable: false),
      pendingFeedbackCount: fb.intOr('pendingCount'),
      monthlyFeedbackCount: fb.intOr('monthlyTotal'),
      openSecurityCount: sec.intOr('openCount'),
      emergencySecurityCount: sec.intOr('emergencyCount'),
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
      overdueItems: overdue
          .objList('items')
          .map(
            (e) => OverdueAlertItem(
              id: e.id('id') ?? e.id('_id') ?? '',
              type: e.strOr('type'),
              typeLabel: e.strOr('typeLabel'),
              title: e.strOr('title'),
              daysOverdue: e.intOr('daysOverdue'),
            ),
          )
          .toList(growable: false),
    );
  }

  static EmergencyModeInfo? emergencyModeFromBody(Object? body) {
    final map = requireMap(body);
    final data = map['data'];
    if (data == null) return null;
    if (data is! JsonMap) return null;
    final id = data.id('_id') ?? data.id('id') ?? '';
    if (id.isEmpty) return null;
    return EmergencyModeInfo(
      id: id,
      level: data.strOr('level', 'security'),
      title: data.strOr('title', 'Chế độ khẩn cấp'),
      instructions: data.strOr('instructions'),
      status: data.strOr('status', 'active'),
      activatedByName: data.strOr('activatedByName'),
      activatedAt: data.dateTime('activatedAt'),
    );
  }
}
