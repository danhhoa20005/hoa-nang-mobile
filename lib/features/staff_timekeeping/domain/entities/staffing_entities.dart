import 'package:equatable/equatable.dart';

/// Lớp được phân công hoặc dạy thay trong `/hr/my-staffing`.
class StaffingClassroom extends Equatable {
  const StaffingClassroom({
    required this.id,
    required this.name,
    this.schoolYear = '',
    this.schoolDay = true,
    this.isCovering = false,
    this.requiredTeachers = 1,
    this.presentTeachers = 0,
    this.quotaStatus = 'sufficient',
    this.assignedNames = const [],
  });

  final String id;
  final String name;
  final String schoolYear;
  final bool schoolDay;
  final bool isCovering;
  final int requiredTeachers;
  final int presentTeachers;
  final String quotaStatus;
  final List<String> assignedNames;

  @override
  List<Object?> get props => [
    id,
    name,
    schoolYear,
    schoolDay,
    isCovering,
    requiredTeachers,
    presentTeachers,
    quotaStatus,
    assignedNames,
  ];
}

/// Ca làm việc cá nhân trong `/hr/my-staffing`.
class StaffingShift extends Equatable {
  const StaffingShift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.validFrom = '',
    this.validUntil = '',
    this.weekdays = const [],
  });

  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final String validFrom;
  final String validUntil;
  final List<int> weekdays;

  @override
  List<Object?> get props => [id, name, startTime, endTime, validFrom, validUntil, weekdays];
}

/// Phân công dạy thay/thay ca trong `/hr/my-staffing`.
class StaffingReplacement extends Equatable {
  const StaffingReplacement({
    required this.id,
    required this.date,
    required this.kind,
    this.targetName = '',
    this.absentEmployeeName = '',
    this.note = '',
  });

  final String id;
  final String date;
  final String kind;
  final String targetName;
  final String absentEmployeeName;
  final String note;

  @override
  List<Object?> get props => [id, date, kind, targetName, absentEmployeeName, note];
}

/// Nhiệm vụ trực trong ngày từ `/hr/my-staffing`.
class StaffingDuty extends Equatable {
  const StaffingDuty({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.employeeName = '',
    this.replacementName = '',
    this.quotaStatus = 'sufficient',
  });

  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final String employeeName;
  final String replacementName;
  final String quotaStatus;

  @override
  List<Object?> get props => [id, name, startTime, endTime, employeeName, replacementName, quotaStatus];
}

/// Lịch phân công trong một ngày (`/hr/my-staffing`).
class MyStaffingData extends Equatable {
  const MyStaffingData({
    required this.date,
    this.classrooms = const [],
    this.shifts = const [],
    this.replacements = const [],
    this.duties = const [],
  });

  final String date;
  final List<StaffingClassroom> classrooms;
  final List<StaffingShift> shifts;
  final List<StaffingReplacement> replacements;
  final List<StaffingDuty> duties;

  bool get isEmpty => classrooms.isEmpty && shifts.isEmpty && replacements.isEmpty && duties.isEmpty;

  @override
  List<Object?> get props => [date, classrooms, shifts, replacements, duties];
}

/// Thông báo nội bộ gửi cho nhân sự (`GET /hr/internal/my-announcements`).
class InternalNotice extends Equatable {
  const InternalNotice({
    required this.id,
    required this.title,
    required this.message,
    this.category = 'general',
    this.priority = 'normal',
    this.targetRoles = const [],
    this.eventAt,
    this.location = '',
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String category;
  final String priority;
  final List<String> targetRoles;
  final DateTime? eventAt;
  final String location;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, title, message, category, priority, targetRoles, eventAt, location, createdAt];
}

/// Trang danh sách thông báo nội bộ.
class InternalNoticesPage extends Equatable {
  const InternalNoticesPage({required this.items, required this.page, required this.hasMore, required this.total});

  final List<InternalNotice> items;
  final int page;
  final bool hasMore;
  final int total;

  @override
  List<Object?> get props => [items, page, hasMore, total];
}
