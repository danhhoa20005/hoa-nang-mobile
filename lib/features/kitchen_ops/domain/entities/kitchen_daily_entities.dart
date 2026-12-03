import 'package:equatable/equatable.dart';

/// Lớp học rút gọn lấy từ `GET /nutrition/classrooms` (bếp không gọi `GET /classrooms`).
class KitchenClassroomSummary extends Equatable {
  const KitchenClassroomSummary({
    required this.id,
    required this.name,
    this.ageGroup = '',
    this.schoolYear = '',
    this.status = 'active',
  });

  final String id;
  final String name;
  final String ageGroup;
  final String schoolYear;
  final String status;

  @override
  List<Object?> get props => [id, name, ageGroup, schoolYear, status];
}

/// Chi tiết kế hoạch suất ăn một lớp trong ngày (`GET /nutrition/servings/daily`).
class ClassroomServingPlan extends Equatable {
  const ClassroomServingPlan({
    required this.classroomId,
    required this.className,
    this.totalEnrolledStudents = 0,
    this.actualPresentStudents = 0,
    this.lateStudents = 0,
    this.absentCount = 0,
    this.unmarkedCount = 0,
    this.recommendedServings = 0,
    this.attendanceComplete = true,
  });

  final String classroomId;
  final String className;
  final int totalEnrolledStudents;
  final int actualPresentStudents;
  final int lateStudents;
  final int absentCount;
  final int unmarkedCount;
  final int recommendedServings;
  final bool attendanceComplete;

  @override
  List<Object?> get props => [
    classroomId,
    className,
    totalEnrolledStudents,
    actualPresentStudents,
    lateStudents,
    absentCount,
    unmarkedCount,
    recommendedServings,
    attendanceComplete,
  ];
}

/// Kế hoạch suất ăn toàn trường trong một ngày làm việc.
class DailyServingPlan extends Equatable {
  const DailyServingPlan({
    required this.dateKey,
    this.totalEnrolledStudents = 0,
    this.totalStudentsPresent = 0,
    this.totalAbsentStudents = 0,
    this.totalUnmarkedStudents = 0,
    this.totalRecommendedServings = 0,
    this.classBreakdown = const [],
  });

  final String dateKey;
  final int totalEnrolledStudents;
  final int totalStudentsPresent;
  final int totalAbsentStudents;
  final int totalUnmarkedStudents;
  final int totalRecommendedServings;
  final List<ClassroomServingPlan> classBreakdown;

  List<ClassroomServingPlan> get missingAttendanceClasses =>
      classBreakdown.where((c) => !c.attendanceComplete || c.unmarkedCount > 0).toList(growable: false);

  @override
  List<Object?> get props => [
    dateKey,
    totalEnrolledStudents,
    totalStudentsPresent,
    totalAbsentStudents,
    totalUnmarkedStudents,
    totalRecommendedServings,
    classBreakdown,
  ];
}

/// Mục lịch sử ghi nhận nấu / giao / nhận suất ăn của lớp.
class MealServingHistoryItem extends Equatable {
  const MealServingHistoryItem({required this.action, required this.count, this.note = '', this.at});

  final String action;
  final int count;
  final String note;
  final DateTime? at;

  @override
  List<Object?> get props => [action, count, note, at];
}

/// Bản ghi vận hành suất ăn theo lớp (`GET /nutrition/servings/operations`).
class MealServingOperation extends Equatable {
  const MealServingOperation({
    required this.id,
    required this.dateKey,
    required this.classroomId,
    required this.plannedAtCook,
    required this.cookedCount,
    this.deliveredCount,
    this.receivedCount,
    this.deliveredAt,
    this.receivedAt,
    this.history = const [],
  });

  final String id;
  final String dateKey;
  final String classroomId;
  final int plannedAtCook;
  final int cookedCount;
  final int? deliveredCount;
  final int? receivedCount;
  final DateTime? deliveredAt;
  final DateTime? receivedAt;
  final List<MealServingHistoryItem> history;

  bool get isDelivered => deliveredAt != null || deliveredCount != null;
  bool get isReceived => receivedAt != null || receivedCount != null;

  @override
  List<Object?> get props => [
    id,
    dateKey,
    classroomId,
    plannedAtCook,
    cookedCount,
    deliveredCount,
    receivedCount,
    deliveredAt,
    receivedAt,
    history,
  ];
}

/// Một dòng đối chiếu suất ăn cuối ngày theo lớp.
class ReconciliationRow extends Equatable {
  const ReconciliationRow({
    required this.classroomId,
    required this.className,
    this.planned = 0,
    this.unmarked = 0,
    this.cooked,
    this.delivered,
    this.received,
  });

  final String classroomId;
  final String className;
  final int planned;
  final int unmarked;
  final int? cooked;
  final int? delivered;
  final int? received;

  @override
  List<Object?> get props => [classroomId, className, planned, unmarked, cooked, delivered, received];
}

/// Tổng hợp tiến độ kiểm thực bữa ăn trong báo cáo đối chiếu.
class ReconciliationSafetyStatus extends Equatable {
  const ReconciliationSafetyStatus({
    required this.mealType,
    this.dishes = 0,
    this.ready = false,
    this.allergyConflicts = 0,
  });

  final String mealType;
  final int dishes;
  final bool ready;
  final int allergyConflicts;

  @override
  List<Object?> get props => [mealType, dishes, ready, allergyConflicts];
}

/// Bản ghi đã chốt sổ bếp cuối ngày (`KitchenDayClosing`).
class KitchenDayClosing extends Equatable {
  const KitchenDayClosing({
    required this.id,
    required this.dateKey,
    this.note = '',
    this.leftoverCookedCount = 0,
    this.disposedCookedCount = 0,
    this.closedAt,
  });

  final String id;
  final String dateKey;
  final String note;
  final int leftoverCookedCount;
  final int disposedCookedCount;
  final DateTime? closedAt;

  @override
  List<Object?> get props => [id, dateKey, note, leftoverCookedCount, disposedCookedCount, closedAt];
}

/// Báo cáo đối soát suất ăn cuối ngày (`GET /nutrition/servings/reconciliation`).
class KitchenReconciliationReport extends Equatable {
  const KitchenReconciliationReport({
    required this.dateKey,
    this.rows = const [],
    this.safety = const [],
    this.blockers = const [],
    this.hasVariance = false,
    this.totalPlanned = 0,
    this.totalCooked = 0,
    this.totalDelivered = 0,
    this.totalReceived = 0,
    this.closing,
  });

  final String dateKey;
  final List<ReconciliationRow> rows;
  final List<ReconciliationSafetyStatus> safety;
  final List<String> blockers;
  final bool hasVariance;
  final int totalPlanned;
  final int totalCooked;
  final int totalDelivered;
  final int totalReceived;
  final KitchenDayClosing? closing;

  bool get isClosed => closing != null;
  bool get canClose => !isClosed && blockers.isEmpty;
  int get undeliveredCookedCount => (totalCooked - totalDelivered).clamp(0, 1000000);

  @override
  List<Object?> get props => [
    dateKey,
    rows,
    safety,
    blockers,
    hasVariance,
    totalPlanned,
    totalCooked,
    totalDelivered,
    totalReceived,
    closing,
  ];
}

/// Một dị ứng thực phẩm của học sinh trong lớp.
class KitchenAllergyItem extends Equatable {
  const KitchenAllergyItem({required this.allergen, this.severity = 'moderate', this.note = ''});

  final String allergen;
  final String severity;
  final String note;

  @override
  List<Object?> get props => [allergen, severity, note];
}

/// Cảnh báo dinh dưỡng/dị ứng của một học sinh (chỉ gồm thông tin tối thiểu cho bếp).
class KitchenDietaryAlert extends Equatable {
  const KitchenDietaryAlert({
    required this.studentId,
    required this.studentName,
    this.allergies = const [],
    this.medicalReviewRequired = false,
    this.medicalNote = '',
  });

  final String studentId;
  final String studentName;
  final List<KitchenAllergyItem> allergies;
  final bool medicalReviewRequired;
  final String medicalNote;

  @override
  List<Object?> get props => [studentId, studentName, allergies, medicalReviewRequired, medicalNote];
}

/// Danh sách cảnh báo dị ứng theo lớp (`GET /nutrition/classrooms/:id/dietary-alerts`).
class ClassroomAllergySummary extends Equatable {
  const ClassroomAllergySummary({
    required this.classroomId,
    required this.classroomName,
    this.count = 0,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomId;
  final String classroomName;
  final int count;
  final List<String> blockedAllergens;
  final List<KitchenDietaryAlert> alerts;

  @override
  List<Object?> get props => [classroomId, classroomName, count, blockedAllergens, alerts];
}
