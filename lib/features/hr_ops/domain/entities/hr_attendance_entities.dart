import 'package:equatable/equatable.dart';

export 'hr_biometrics_entities.dart';

/// Một dòng chấm công trong ngày toàn trường (`GET /timekeeping/daily?date=`).
class DailyTimekeepingRow extends Equatable {
  const DailyTimekeepingRow({
    required this.employeeId,
    required this.employeeName,
    required this.employeeCode,
    required this.role,
    required this.missing,
    this.shiftName,
    this.shiftStart,
    this.shiftEnd,
    this.scheduledStartTime,
    this.checkInTime,
    this.checkOutTime,
    this.status = '',
    this.source = '',
    this.checkInSource = '',
    this.checkOutSource = '',
    this.workingMinutes,
    this.lateMinutes,
    this.earlyLeaveMinutes,
    this.overtimeMinutes,
    this.note = '',
    this.finalized = false,
  });

  final String employeeId;
  final String employeeName;
  final String employeeCode;
  final String role;
  final bool missing;
  final String? shiftName;
  final String? shiftStart;
  final String? shiftEnd;
  final String? scheduledStartTime;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status;
  final String source;
  final String checkInSource;
  final String checkOutSource;
  final int? workingMinutes;
  final int? lateMinutes;
  final int? earlyLeaveMinutes;
  final int? overtimeMinutes;
  final String note;
  final bool finalized;

  bool get hasNoPunch => checkInTime == null && checkOutTime == null;
  bool get isComplete => !missing && checkInTime != null && checkOutTime != null;
  bool get isLate => (lateMinutes ?? 0) > 0;

  @override
  List<Object?> get props => [
    employeeId,
    employeeName,
    employeeCode,
    role,
    missing,
    shiftName,
    shiftStart,
    shiftEnd,
    scheduledStartTime,
    checkInTime,
    checkOutTime,
    status,
    source,
    checkInSource,
    checkOutSource,
    workingMinutes,
    lateMinutes,
    earlyLeaveMinutes,
    overtimeMinutes,
    note,
    finalized,
  ];
}

/// Báo cáo chấm công toàn trường một ngày (`GET /timekeeping/daily`).
class DailyTimekeepingReport extends Equatable {
  const DailyTimekeepingReport({required this.date, this.rows = const []});

  final String date;
  final List<DailyTimekeepingRow> rows;

  int get checkedInCount => rows.where((r) => r.checkInTime != null).length;
  int get missingCount => rows.where((r) => r.missing).length;
  int get lateCount => rows.where((r) => (r.lateMinutes ?? 0) > 0).length;

  @override
  List<Object?> get props => [date, rows];
}

/// Đơn bổ sung / điều chỉnh công đang chờ Hiệu trưởng duyệt (CHỈ XEM với HR).
class PendingCorrectionItem extends Equatable {
  const PendingCorrectionItem({
    required this.id,
    required this.employeeName,
    required this.workDate,
    required this.adjustmentType,
    required this.requestedTime,
    required this.reason,
    required this.status,
    this.userId = '',
    this.username = '',
    this.requestType = '',
    this.requestedAt,
    this.version = 1,
    this.submittedAt,
  });

  final String id;
  final String userId;
  final String employeeName;
  final String username;
  final DateTime? workDate;
  final String adjustmentType;
  final String requestType;
  final String requestedTime;
  final DateTime? requestedAt;
  final String reason;
  final String status;
  final int version;
  final DateTime? submittedAt;

  @override
  List<Object?> get props => [
    id,
    userId,
    employeeName,
    username,
    workDate,
    adjustmentType,
    requestType,
    requestedTime,
    requestedAt,
    reason,
    status,
    version,
    submittedAt,
  ];
}

/// Sự kiện quét khuôn mặt / thẻ trực tiếp gần nhất (`GET /timekeeping/live-events`).
class LiveScanEvent extends Equatable {
  const LiveScanEvent({
    required this.id,
    required this.title,
    required this.message,
    this.type = '',
    this.tone = 'info',
    this.subjectType = '',
    this.personCode = '',
    this.fullName = '',
    this.className = '',
    this.deviceName = '',
    this.occurredAt,
  });

  final String id;
  final String type;
  final String tone;
  final String title;
  final String message;
  final String subjectType;
  final String personCode;
  final String fullName;
  final String className;
  final String deviceName;
  final DateTime? occurredAt;

  @override
  List<Object?> get props => [
    id,
    type,
    tone,
    title,
    message,
    subjectType,
    personCode,
    fullName,
    className,
    deviceName,
    occurredAt,
  ];
}

/// Tổng hợp ngày nghỉ năm theo từng nhân sự (`GET /hr/leave-requests/overview`).
class EmployeeLeaveSummary extends Equatable {
  const EmployeeLeaveSummary({
    required this.employeeId,
    required this.employeeCode,
    required this.fullName,
    required this.payrollRole,
    required this.approvedDays,
    required this.pendingDays,
  });

  final String employeeId;
  final String employeeCode;
  final String fullName;
  final String payrollRole;
  final int approvedDays;
  final int pendingDays;

  @override
  List<Object?> get props => [employeeId, employeeCode, fullName, payrollRole, approvedDays, pendingDays];
}

/// Ảnh hưởng thiếu ca trực do nhân viên nghỉ phép.
class UncoveredShiftImpact extends Equatable {
  const UncoveredShiftImpact({required this.id, required this.shiftName, required this.employeeName});

  final String id;
  final String shiftName;
  final String employeeName;

  @override
  List<Object?> get props => [id, shiftName, employeeName];
}

/// Đơn nghỉ phép nhân sự ở chế độ CHỈ XEM cho HR (`GET /hr/leave-requests`).
class HrLeaveRequestItem extends Equatable {
  const HrLeaveRequestItem({
    required this.id,
    required this.employeeId,
    required this.employeeCode,
    required this.employeeName,
    required this.leaveType,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.departmentName = '',
    this.startDate,
    this.endDate,
    this.workDates = const [],
    this.approvedByName = '',
    this.rejectionReason = '',
  });

  final String id;
  final String employeeId;
  final String employeeCode;
  final String employeeName;
  final String departmentName;
  final String leaveType;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String> workDates;
  final double totalDays;
  final String reason;
  final String status;
  final String approvedByName;
  final String rejectionReason;

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeCode,
    employeeName,
    departmentName,
    leaveType,
    startDate,
    endDate,
    workDates,
    totalDays,
    reason,
    status,
    approvedByName,
    rejectionReason,
  ];
}

/// Tổng hợp nghỉ phép & ảnh hưởng thiếu hụt giáo viên/ca trực (`GET /hr/leave-requests/overview`).
class LeaveOverviewReport extends Equatable {
  const LeaveOverviewReport({
    required this.year,
    required this.date,
    required this.missingTeacherTotal,
    this.employees = const [],
    this.shortageClassroomNames = const [],
    this.uncoveredShifts = const [],
  });

  final int year;
  final String date;
  final int missingTeacherTotal;
  final List<EmployeeLeaveSummary> employees;
  final List<String> shortageClassroomNames;
  final List<UncoveredShiftImpact> uncoveredShifts;

  @override
  List<Object?> get props => [year, date, missingTeacherTotal, employees, shortageClassroomNames, uncoveredShifts];
}
