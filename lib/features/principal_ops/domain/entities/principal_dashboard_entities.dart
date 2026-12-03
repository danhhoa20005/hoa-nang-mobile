import 'package:equatable/equatable.dart';

import 'principal_alert_entities.dart';

export 'principal_alert_entities.dart';

/// Tổng hợp số liệu điều hành toàn trường hoặc chuyên môn bán trú (`GET /reports/executive-summary`).
class ExecutiveSummary extends Equatable {
  const ExecutiveSummary({
    required this.workspaceMode,
    required this.selectedMonth,
    required this.today,
    required this.actorName,
    required this.actorPositionLabel,
    required this.campus,
    required this.students,
    required this.hr,
    required this.boarding,
    this.finance,
    this.executiveApprovals = const [],
    this.academicCareApprovals = const [],
    this.pendingFeedbackCount = 0,
    this.monthlyFeedbackCount = 0,
    this.openSecurityCount = 0,
    this.emergencySecurityCount = 0,
  });

  final String workspaceMode;
  final String selectedMonth;
  final String today;
  final String actorName;
  final String actorPositionLabel;
  final String campus;
  final StudentAttendanceOverview students;
  final HrPayrollOverview hr;
  final BoardingOverview boarding;
  final FinanceOverview? finance;
  final List<ApprovalCounterItem> executiveApprovals;
  final List<ApprovalCounterItem> academicCareApprovals;
  final int pendingFeedbackCount;
  final int monthlyFeedbackCount;
  final int openSecurityCount;
  final int emergencySecurityCount;

  bool get isVicePrincipalMode => workspaceMode == 'vice_principal';

  @override
  List<Object?> get props => [
    workspaceMode,
    selectedMonth,
    today,
    actorName,
    actorPositionLabel,
    campus,
    students,
    hr,
    boarding,
    finance,
    executiveApprovals,
    academicCareApprovals,
    pendingFeedbackCount,
    monthlyFeedbackCount,
    openSecurityCount,
    emergencySecurityCount,
  ];
}

/// Khối sĩ số và chuyên cần học sinh trong ngày.
class StudentAttendanceOverview extends Equatable {
  const StudentAttendanceOverview({
    required this.totalEnrolled,
    required this.totalClassrooms,
    required this.totalCapacity,
    required this.occupancyRate,
    required this.attendedToday,
    required this.presentToday,
    required this.lateToday,
    required this.excusedAbsentToday,
    required this.unexcusedAbsentToday,
    required this.notCheckedInToday,
    required this.pickedUpToday,
    required this.atSchoolWaitingPickup,
    required this.todayAttendanceRate,
    required this.classesCompletedAttendance,
    required this.classesWithDailyCare,
    this.nurseryBlock,
    this.kindergartenBlock,
    this.byClass = const [],
  });

  final int totalEnrolled;
  final int totalClassrooms;
  final int totalCapacity;
  final int occupancyRate;
  final int attendedToday;
  final int presentToday;
  final int lateToday;
  final int excusedAbsentToday;
  final int unexcusedAbsentToday;
  final int notCheckedInToday;
  final int pickedUpToday;
  final int atSchoolWaitingPickup;
  final int todayAttendanceRate;
  final int classesCompletedAttendance;
  final int classesWithDailyCare;
  final AttendanceBlockStat? nurseryBlock;
  final AttendanceBlockStat? kindergartenBlock;
  final List<ClassAttendanceSummaryItem> byClass;

  @override
  List<Object?> get props => [
    totalEnrolled,
    totalClassrooms,
    totalCapacity,
    occupancyRate,
    attendedToday,
    presentToday,
    lateToday,
    excusedAbsentToday,
    unexcusedAbsentToday,
    notCheckedInToday,
    pickedUpToday,
    atSchoolWaitingPickup,
    todayAttendanceRate,
    classesCompletedAttendance,
    classesWithDailyCare,
    nurseryBlock,
    kindergartenBlock,
    byClass,
  ];
}

/// Khối nhân sự và tổng hợp quỹ lương tháng (quỹ lương null với Phó Hiệu trưởng).
class HrPayrollOverview extends Equatable {
  const HrPayrollOverview({
    required this.totalStaff,
    required this.activeStaffCount,
    required this.checkedInStaffToday,
    required this.lateStaffToday,
    required this.shortageClassCount,
    required this.missingTeacherTotal,
    required this.pendingLeaveCount,
    this.onLeaveStaffCount = 0,
    this.teacherShortages = const [],
    this.pendingLeaves = const [],
    this.payrollTotalNet,
    this.payrollPendingCount,
    this.payrollPendingAmount,
  });

  final int totalStaff;
  final int activeStaffCount;
  final int checkedInStaffToday;
  final int lateStaffToday;
  final int shortageClassCount;
  final int missingTeacherTotal;
  final int pendingLeaveCount;
  final int onLeaveStaffCount;
  final List<TeacherShortageAlert> teacherShortages;
  final List<ExecutivePendingLeaveItem> pendingLeaves;
  final int? payrollTotalNet;
  final int? payrollPendingCount;
  final int? payrollPendingAmount;

  @override
  List<Object?> get props => [
    totalStaff,
    activeStaffCount,
    checkedInStaffToday,
    lateStaffToday,
    shortageClassCount,
    missingTeacherTotal,
    pendingLeaveCount,
    onLeaveStaffCount,
    teacherShortages,
    pendingLeaves,
    payrollTotalNet,
    payrollPendingCount,
    payrollPendingAmount,
  ];
}

/// Khối tài chính tháng (chỉ có ở chế độ Hiệu trưởng).
class FinanceOverview extends Equatable {
  const FinanceOverview({
    required this.month,
    required this.period,
    required this.totalBilled,
    required this.totalCollected,
    required this.totalRemaining,
    required this.overdueDebt,
    required this.collectionRate,
    required this.tuitionIncome,
    required this.totalOutflow,
    required this.netCashflow,
  });

  final String month;
  final String period;
  final int totalBilled;
  final int totalCollected;
  final int totalRemaining;
  final int overdueDebt;
  final int collectionRate;
  final int tuitionIncome;
  final int totalOutflow;
  final int netCashflow;

  @override
  List<Object?> get props => [
    month,
    period,
    totalBilled,
    totalCollected,
    totalRemaining,
    overdueDebt,
    collectionRate,
    tuitionIncome,
    totalOutflow,
    netCashflow,
  ];
}

/// Khối bán trú, bếp ăn và an toàn thực phẩm 24h.
class BoardingOverview extends Equatable {
  const BoardingOverview({
    required this.activeMenuName,
    required this.hasApprovedMenuToday,
    required this.plannedMealsToday,
    required this.cookedMealsToday,
    required this.deliveredMealsToday,
    required this.receivedMealsToday,
    required this.mealDiscrepanciesCount,
    required this.storedSamplesCount,
    required this.heldInspectionsCount,
    required this.isSample24hComplete,
    required this.allergyStudentCount,
    required this.nearExpiryCount,
    this.mealDiscrepancies = const [],
    this.allergyStudents = const [],
    this.nearExpiryItems = const [],
  });

  final String activeMenuName;
  final bool hasApprovedMenuToday;
  final int plannedMealsToday;
  final int cookedMealsToday;
  final int deliveredMealsToday;
  final int receivedMealsToday;
  final int mealDiscrepanciesCount;
  final int storedSamplesCount;
  final int heldInspectionsCount;
  final bool isSample24hComplete;
  final int allergyStudentCount;
  final int nearExpiryCount;
  final List<KitchenDiscrepancyAlert> mealDiscrepancies;
  final List<ExecutiveAllergyStudentItem> allergyStudents;
  final List<KitchenNearExpiryAlert> nearExpiryItems;

  @override
  List<Object?> get props => [
    activeMenuName,
    hasApprovedMenuToday,
    plannedMealsToday,
    cookedMealsToday,
    deliveredMealsToday,
    receivedMealsToday,
    mealDiscrepanciesCount,
    storedSamplesCount,
    heldInspectionsCount,
    isSample24hComplete,
    allergyStudentCount,
    nearExpiryCount,
    mealDiscrepancies,
    allergyStudents,
    nearExpiryItems,
  ];
}
