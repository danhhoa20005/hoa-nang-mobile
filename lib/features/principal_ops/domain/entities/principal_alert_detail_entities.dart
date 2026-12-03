import 'package:equatable/equatable.dart';

/// Cảnh báo lớp thiếu giáo viên đứng lớp hôm nay.
class TeacherShortageAlert extends Equatable {
  const TeacherShortageAlert({
    required this.classroomId,
    required this.className,
    required this.requiredTeachers,
    required this.presentTeachers,
    required this.missingTeachers,
    this.schoolYear = '',
  });

  final String classroomId;
  final String className;
  final int requiredTeachers;
  final int presentTeachers;
  final int missingTeachers;
  final String schoolYear;

  @override
  List<Object?> get props => [classroomId, className, requiredTeachers, presentTeachers, missingTeachers, schoolYear];
}

/// Ca trực chưa có người phụ trách trong ngày.
class UncoveredDutyAlert extends Equatable {
  const UncoveredDutyAlert({
    required this.shiftId,
    required this.shiftType,
    required this.employeeName,
    required this.time,
  });

  final String shiftId;
  final String shiftType;
  final String employeeName;
  final String time;

  @override
  List<Object?> get props => [shiftId, shiftType, employeeName, time];
}

/// Chi tiết tình hình đón trả theo từng lớp trong `pickupAlerts`.
class PickupClassAlert extends Equatable {
  const PickupClassAlert({
    required this.classroomId,
    required this.className,
    required this.totalEnrolled,
    required this.notArrived,
    required this.atSchool,
    required this.pickedUp,
    required this.absent,
    this.waitingStudentNames = const [],
  });

  final String classroomId;
  final String className;
  final int totalEnrolled;
  final int notArrived;
  final int atSchool;
  final int pickedUp;
  final int absent;
  final List<String> waitingStudentNames;

  @override
  List<Object?> get props => [
    classroomId,
    className,
    totalEnrolled,
    notArrived,
    atSchool,
    pickedUp,
    absent,
    waitingStudentNames,
  ];
}

/// Thực phẩm sắp hết hạn hoặc đã quá hạn trong kho bếp.
class KitchenNearExpiryAlert extends Equatable {
  const KitchenNearExpiryAlert({
    required this.ingredientName,
    required this.status,
    required this.quantity,
    required this.unit,
    this.lotNumber = '',
    this.expiryDate,
  });

  final String ingredientName;
  final String status;
  final double quantity;
  final String unit;
  final String lotNumber;
  final DateTime? expiryDate;

  @override
  List<Object?> get props => [ingredientName, status, quantity, unit, lotNumber, expiryDate];
}

/// Sai lệch suất ăn giữa kế hoạch / thực nấu / giao / nhận tại lớp.
class KitchenDiscrepancyAlert extends Equatable {
  const KitchenDiscrepancyAlert({
    required this.className,
    required this.message,
    this.classroomId = '',
    this.type = 'discrepancy',
  });

  final String className;
  final String message;
  final String classroomId;
  final String type;

  @override
  List<Object?> get props => [className, message, classroomId, type];
}

/// Lượt kiểm thực đang bị giữ / từ chối nguyên liệu.
class KitchenHeldInspectionAlert extends Equatable {
  const KitchenHeldInspectionAlert({
    required this.id,
    required this.mealType,
    required this.mealDateKey,
    required this.stage,
    this.inspectorName = '',
  });

  final String id;
  final String mealType;
  final String mealDateKey;
  final String stage;
  final String inspectorName;

  @override
  List<Object?> get props => [id, mealType, mealDateKey, stage, inspectorName];
}

/// Đề xuất bếp đang chờ xử lý trong tổng hợp cảnh báo.
class KitchenPendingRequestAlert extends Equatable {
  const KitchenPendingRequestAlert({
    required this.id,
    required this.requestType,
    required this.title,
    required this.priority,
    this.createdAt,
  });

  final String id;
  final String requestType;
  final String title;
  final String priority;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, requestType, title, priority, createdAt];
}

/// Cảnh báo dị ứng / bệnh lý gắn với thực đơn.
class MenuAllergyWarningAlert extends Equatable {
  const MenuAllergyWarningAlert({
    required this.studentName,
    required this.dishName,
    this.allergenMatched = '',
    this.diseaseMatched = '',
    this.dayOfWeek = '',
    this.mealType = '',
    this.resolved = false,
  });

  final String studentName;
  final String dishName;
  final String allergenMatched;
  final String diseaseMatched;
  final String dayOfWeek;
  final String mealType;
  final bool resolved;

  @override
  List<Object?> get props => [studentName, dishName, allergenMatched, diseaseMatched, dayOfWeek, mealType, resolved];
}

/// Thống kê chuyên cần theo khối độ tuổi (Nhà trẻ / Mẫu giáo).
class AttendanceBlockStat extends Equatable {
  const AttendanceBlockStat({
    required this.label,
    required this.enrolled,
    required this.attendedToday,
    required this.rate,
  });

  final String label;
  final int enrolled;
  final int attendedToday;
  final int rate;

  @override
  List<Object?> get props => [label, enrolled, attendedToday, rate];
}

/// Tổng hợp chuyên cần & bán trú từng lớp từ `executive-summary`.
class ClassAttendanceSummaryItem extends Equatable {
  const ClassAttendanceSummaryItem({
    required this.classroomId,
    required this.className,
    required this.ageGroup,
    required this.ageBucket,
    required this.homeroomTeacherName,
    required this.enrolled,
    required this.capacity,
    required this.attendedToday,
    required this.presentToday,
    required this.lateToday,
    required this.absentToday,
    required this.notCheckedInToday,
    required this.pickedUpToday,
    required this.waitingPickupToday,
    required this.allergyCount,
    required this.attendanceRate,
    required this.hasDailyCareToday,
  });

  final String classroomId;
  final String className;
  final String ageGroup;
  final String ageBucket;
  final String homeroomTeacherName;
  final int enrolled;
  final int capacity;
  final int attendedToday;
  final int presentToday;
  final int lateToday;
  final int absentToday;
  final int notCheckedInToday;
  final int pickedUpToday;
  final int waitingPickupToday;
  final int allergyCount;
  final int attendanceRate;
  final bool hasDailyCareToday;

  @override
  List<Object?> get props => [
    classroomId,
    className,
    ageGroup,
    ageBucket,
    homeroomTeacherName,
    enrolled,
    capacity,
    attendedToday,
    presentToday,
    lateToday,
    absentToday,
    notCheckedInToday,
    pickedUpToday,
    waitingPickupToday,
    allergyCount,
    attendanceRate,
    hasDailyCareToday,
  ];
}

/// Tóm tắt đơn nghỉ phép nhân sự đang chờ duyệt trong `executive-summary`.
class ExecutivePendingLeaveItem extends Equatable {
  const ExecutivePendingLeaveItem({
    required this.id,
    required this.employeeName,
    required this.leaveType,
    required this.reason,
    this.startDate,
    this.endDate,
  });

  final String id;
  final String employeeName;
  final String leaveType;
  final String reason;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  List<Object?> get props => [id, employeeName, leaveType, reason, startDate, endDate];
}

/// Học sinh có dị ứng thực phẩm trong tổng hợp bán trú.
class ExecutiveAllergyStudentItem extends Equatable {
  const ExecutiveAllergyStudentItem({
    required this.studentId,
    required this.studentName,
    required this.className,
    this.allergens = const [],
  });

  final String studentId;
  final String studentName;
  final String className;
  final List<String> allergens;

  @override
  List<Object?> get props => [studentId, studentName, className, allergens];
}
