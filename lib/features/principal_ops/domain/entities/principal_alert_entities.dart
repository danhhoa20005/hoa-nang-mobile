import 'package:equatable/equatable.dart';

import 'principal_alert_detail_entities.dart';
import 'principal_security_entities.dart';

export 'principal_alert_detail_entities.dart';

/// Một mục đếm hàng đợi phê duyệt trên bảng điều khiển.
class ApprovalCounterItem extends Equatable {
  const ApprovalCounterItem({
    required this.key,
    required this.label,
    required this.count,
    this.amount,
    this.description = '',
  });

  final String key;
  final String label;
  final int count;
  final int? amount;
  final String description;

  @override
  List<Object?> get props => [key, label, count, amount, description];
}

/// Bộ đếm nhanh công việc cần Ban Giám hiệu xem xét (`GET /reports/principal-work`).
class PrincipalWorkCounts extends Equatable {
  const PrincipalWorkCounts({
    this.payroll = 0,
    this.leave = 0,
    this.refunds = 0,
    this.operatingExpenses = 0,
    this.profileChanges = 0,
    this.parentFeedback = 0,
  });

  final int payroll;
  final int leave;
  final int refunds;
  final int operatingExpenses;
  final int profileChanges;
  final int parentFeedback;

  int get totalExecutive => payroll + leave + refunds + operatingExpenses + profileChanges + parentFeedback;
  int get totalVicePrincipal => leave + profileChanges + parentFeedback;

  @override
  List<Object?> get props => [payroll, leave, refunds, operatingExpenses, profileChanges, parentFeedback];
}

/// Cảnh báo điều hành ưu tiên (`GET /reports/principal-alerts`).
class PrincipalAlerts extends Equatable {
  const PrincipalAlerts({
    required this.date,
    this.teacherShortageCount = 0,
    this.missingTeacherTotal = 0,
    this.uncoveredShiftsCount = 0,
    this.totalAtSchool = 0,
    this.openSecurityIncidents = 0,
    this.emergencySecurityIncidents = 0,
    this.unacknowledgedSecurityIncidents = 0,
    this.nearExpiryCount = 0,
    this.mealDiscrepanciesCount = 0,
    this.heldInspectionsCount = 0,
    this.pendingKitchenRequestsCount = 0,
    this.overdueItems = const [],
    this.teacherShortages = const [],
    this.uncoveredDuties = const [],
    this.pickupClasses = const [],
    this.securityIncidents = const [],
    this.nearExpiryItems = const [],
    this.mealDiscrepancies = const [],
    this.heldInspections = const [],
    this.pendingKitchenRequests = const [],
    this.menuWarnings = const [],
  });

  final String date;
  final int teacherShortageCount;
  final int missingTeacherTotal;
  final int uncoveredShiftsCount;
  final int totalAtSchool;
  final int openSecurityIncidents;
  final int emergencySecurityIncidents;
  final int unacknowledgedSecurityIncidents;
  final int nearExpiryCount;
  final int mealDiscrepanciesCount;
  final int heldInspectionsCount;
  final int pendingKitchenRequestsCount;
  final List<OverdueAlertItem> overdueItems;
  final List<TeacherShortageAlert> teacherShortages;
  final List<UncoveredDutyAlert> uncoveredDuties;
  final List<PickupClassAlert> pickupClasses;
  final List<SecurityIncidentItem> securityIncidents;
  final List<KitchenNearExpiryAlert> nearExpiryItems;
  final List<KitchenDiscrepancyAlert> mealDiscrepancies;
  final List<KitchenHeldInspectionAlert> heldInspections;
  final List<KitchenPendingRequestAlert> pendingKitchenRequests;
  final List<MenuAllergyWarningAlert> menuWarnings;

  @override
  List<Object?> get props => [
    date,
    teacherShortageCount,
    missingTeacherTotal,
    uncoveredShiftsCount,
    totalAtSchool,
    openSecurityIncidents,
    emergencySecurityIncidents,
    unacknowledgedSecurityIncidents,
    nearExpiryCount,
    mealDiscrepanciesCount,
    heldInspectionsCount,
    pendingKitchenRequestsCount,
    overdueItems,
    teacherShortages,
    uncoveredDuties,
    pickupClasses,
    securityIncidents,
    nearExpiryItems,
    mealDiscrepancies,
    heldInspections,
    pendingKitchenRequests,
    menuWarnings,
  ];
}

/// Một mục phê duyệt hoặc nhiệm vụ quá hạn trong `principal-alerts`.
class OverdueAlertItem extends Equatable {
  const OverdueAlertItem({
    required this.id,
    required this.type,
    required this.typeLabel,
    required this.title,
    required this.daysOverdue,
    this.createdAt,
    this.dueDate,
  });

  final String id;
  final String type;
  final String typeLabel;
  final String title;
  final int daysOverdue;
  final DateTime? createdAt;
  final DateTime? dueDate;

  @override
  List<Object?> get props => [id, type, typeLabel, title, daysOverdue, createdAt, dueDate];
}

/// Trạng thái chế độ khẩn cấp tại cổng trường (`GET /guard/emergency-mode`).
class EmergencyModeInfo extends Equatable {
  const EmergencyModeInfo({
    required this.id,
    required this.level,
    required this.title,
    required this.instructions,
    required this.status,
    required this.activatedByName,
    this.activatedAt,
  });

  final String id;
  final String level;
  final String title;
  final String instructions;
  final String status;
  final String activatedByName;
  final DateTime? activatedAt;

  bool get isActive => status == 'active';

  @override
  List<Object?> get props => [id, level, title, instructions, status, activatedByName, activatedAt];
}
