import 'package:equatable/equatable.dart';

import 'principal_alert_detail_entities.dart';

/// Một bản ghi lịch sử quyết định phê duyệt chỉ đọc (`GET /reports/principal-decisions`).
class PrincipalDecisionRecord extends Equatable {
  const PrincipalDecisionRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.subject,
    required this.actor,
    required this.status,
    this.at,
  });

  final String id;
  final String type;
  final String title;
  final String subject;
  final String actor;
  final String status;
  final DateTime? at;

  @override
  List<Object?> get props => [id, type, title, subject, actor, status, at];
}

/// Chi tiết thực đơn tuần theo ngày (`GET /nutrition/menus/:id`) để BGH duyệt có đủ thông tin.
class WeeklyMenuDetail extends Equatable {
  const WeeklyMenuDetail({
    required this.id,
    required this.className,
    required this.schoolYear,
    required this.weekNumber,
    required this.status,
    required this.dietaryType,
    required this.createdByName,
    this.medicalNotes = '',
    this.allergensExcluded = const [],
    this.allergyWarnings = const [],
    this.days = const [],
    this.startDate,
    this.endDate,
  });

  final String id;
  final String className;
  final String schoolYear;
  final int weekNumber;
  final String status;
  final String dietaryType;
  final String createdByName;
  final String medicalNotes;
  final List<String> allergensExcluded;
  final List<MenuAllergyWarningAlert> allergyWarnings;
  final List<WeeklyMenuDayMeal> days;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  List<Object?> get props => [
    id,
    className,
    schoolYear,
    weekNumber,
    status,
    dietaryType,
    createdByName,
    medicalNotes,
    allergensExcluded,
    allergyWarnings,
    days,
    startDate,
    endDate,
  ];
}

/// Bữa ăn trong một ngày của thực đơn tuần.
class WeeklyMenuDayMeal extends Equatable {
  const WeeklyMenuDayMeal({
    required this.dayOfWeek,
    this.date,
    this.breakfast = const [],
    this.morningSnack = const [],
    this.lunch = const [],
    this.afternoonSnack = const [],
    this.totalCalories = 0,
  });

  final String dayOfWeek;
  final DateTime? date;
  final List<String> breakfast;
  final List<String> morningSnack;
  final List<String> lunch;
  final List<String> afternoonSnack;
  final int totalCalories;

  @override
  List<Object?> get props => [dayOfWeek, date, breakfast, morningSnack, lunch, afternoonSnack, totalCalories];
}

/// Báo cáo điểm danh chi tiết từng học sinh của một lớp (`GET /reports/class/:classroomId`).
class ClassAttendanceReport extends Equatable {
  const ClassAttendanceReport({
    required this.classroomId,
    required this.className,
    required this.totalStudents,
    required this.present,
    required this.absent,
    required this.late,
    required this.absentPermission,
    this.date,
    this.details = const [],
  });

  final String classroomId;
  final String className;
  final int totalStudents;
  final int present;
  final int absent;
  final int late;
  final int absentPermission;
  final DateTime? date;
  final List<ClassAttendanceStudentRow> details;

  @override
  List<Object?> get props => [
    classroomId,
    className,
    totalStudents,
    present,
    absent,
    late,
    absentPermission,
    date,
    details,
  ];
}

/// Trạng thái điểm danh một học sinh trong lớp (chỉ đọc).
class ClassAttendanceStudentRow extends Equatable {
  const ClassAttendanceStudentRow({
    required this.studentId,
    required this.studentName,
    required this.status,
    this.checkInTime,
    this.note = '',
  });

  final String studentId;
  final String studentName;
  final String status;
  final DateTime? checkInTime;
  final String note;

  @override
  List<Object?> get props => [studentId, studentName, status, checkInTime, note];
}

/// Ảnh chụp phân công nhân sự toàn trường (`GET /hr/staffing`).
class HrStaffingSnapshot extends Equatable {
  const HrStaffingSnapshot({
    required this.date,
    required this.totalClassrooms,
    required this.missingTeacherTotal,
    required this.uncoveredShiftsCount,
    required this.activeReplacementsCount,
    this.classrooms = const [],
    this.teacherShortages = const [],
    this.uncoveredDuties = const [],
    this.replacements = const [],
  });

  final String date;
  final int totalClassrooms;
  final int missingTeacherTotal;
  final int uncoveredShiftsCount;
  final int activeReplacementsCount;
  final List<StaffingClassroomItem> classrooms;
  final List<TeacherShortageAlert> teacherShortages;
  final List<UncoveredDutyAlert> uncoveredDuties;
  final List<StaffReplacementSummary> replacements;

  @override
  List<Object?> get props => [
    date,
    totalClassrooms,
    missingTeacherTotal,
    uncoveredShiftsCount,
    activeReplacementsCount,
    classrooms,
    teacherShortages,
    uncoveredDuties,
    replacements,
  ];
}

/// Hiện diện giáo viên đứng lớp của một lớp trong `GET /hr/staffing`.
class StaffingClassroomItem extends Equatable {
  const StaffingClassroomItem({
    required this.classroomId,
    required this.className,
    required this.requiredTeachers,
    required this.presentTeachers,
    required this.missingTeachers,
  });

  final String classroomId;
  final String className;
  final int requiredTeachers;
  final int presentTeachers;
  final int missingTeachers;

  @override
  List<Object?> get props => [classroomId, className, requiredTeachers, presentTeachers, missingTeachers];
}

/// Thông tin điều động dạy thay / trực thay đang hiệu lực trong ngày.
class StaffReplacementSummary extends Equatable {
  const StaffReplacementSummary({
    required this.id,
    required this.absentEmployeeName,
    required this.replacementEmployeeName,
    this.className = '',
    this.shiftName = '',
  });

  final String id;
  final String absentEmployeeName;
  final String replacementEmployeeName;
  final String className;
  final String shiftName;

  @override
  List<Object?> get props => [id, absentEmployeeName, replacementEmployeeName, className, shiftName];
}

/// Chấm công hằng ngày toàn trường (`GET /timekeeping/daily`).
class DailyTimekeepingSummary extends Equatable {
  const DailyTimekeepingSummary({required this.date, this.rows = const []});

  final String date;
  final List<DailyTimekeepingRow> rows;

  int get checkedInCount => rows.where((r) => r.checkInTime != null).length;
  int get lateCount => rows.where((r) => (r.lateMinutes ?? 0) > 0 || r.isLate).length;
  int get missingCheckInCount => rows.where((r) => !r.isOnLeave && r.checkInTime == null).length;
  int get onLeaveCount => rows.where((r) => r.isOnLeave).length;

  @override
  List<Object?> get props => [date, rows];
}

/// Một dòng chấm công nhân sự trong ngày (chỉ đọc).
class DailyTimekeepingRow extends Equatable {
  const DailyTimekeepingRow({
    required this.employeeId,
    required this.employeeName,
    required this.employeeCode,
    required this.role,
    this.shiftName = '',
    this.shiftTime = '',
    this.checkInTime,
    this.checkOutTime,
    this.recordStatus = '',
    this.isLate = false,
    this.lateMinutes,
    this.missing = false,
  });

  final String employeeId;
  final String employeeName;
  final String employeeCode;
  final String role;
  final String shiftName;
  final String shiftTime;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String recordStatus;
  final bool isLate;
  final int? lateMinutes;
  final bool missing;

  bool get isOnLeave => recordStatus == 'leave' || recordStatus == 'on_leave';

  @override
  List<Object?> get props => [
    employeeId,
    employeeName,
    employeeCode,
    role,
    shiftName,
    shiftTime,
    checkInTime,
    checkOutTime,
    recordStatus,
    isLate,
    lateMinutes,
    missing,
  ];
}
