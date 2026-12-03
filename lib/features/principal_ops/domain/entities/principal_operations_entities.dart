import 'package:equatable/equatable.dart';

/// Lớp học thuộc phân hệ điều hành (`GET /classrooms`).
class PrincipalClassroom extends Equatable {
  const PrincipalClassroom({
    required this.id,
    required this.name,
    required this.fullName,
    required this.ageGroup,
    required this.schoolYear,
    required this.campus,
    required this.maxSize,
    required this.currentStudents,
    required this.status,
    this.homeroomTeacherId = '',
    this.homeroomTeacherName = '',
  });

  final String id;
  final String name;
  final String fullName;
  final String ageGroup;
  final String schoolYear;
  final String campus;
  final int maxSize;
  final int currentStudents;
  final String status;
  final String homeroomTeacherId;
  final String homeroomTeacherName;

  @override
  List<Object?> get props => [
    id,
    name,
    fullName,
    ageGroup,
    schoolYear,
    campus,
    maxSize,
    currentStudents,
    status,
    homeroomTeacherId,
    homeroomTeacherName,
  ];
}

/// Ứng viên giáo viên chủ nhiệm (`GET /classrooms/teacher-candidates`).
class TeacherCandidate extends Equatable {
  const TeacherCandidate({
    required this.id,
    required this.fullName,
    required this.username,
    this.employeeCode = '',
    this.campus = '',
  });

  final String id;
  final String fullName;
  final String username;
  final String employeeCode;
  final String campus;

  @override
  List<Object?> get props => [id, fullName, username, employeeCode, campus];
}

/// Học sinh trong danh sách điều hành (`GET /students`).
class PrincipalStudent extends Equatable {
  const PrincipalStudent({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.classroomId,
    required this.className,
    required this.status,
    this.gender = '',
    this.birthDate,
  });

  final String id;
  final String studentCode;
  final String fullName;
  final String classroomId;
  final String className;
  final String status;
  final String gender;
  final DateTime? birthDate;

  @override
  List<Object?> get props => [id, studentCode, fullName, classroomId, className, status, gender, birthDate];
}

/// Đơn xin nghỉ học sinh (`GET /attendance/leave-requests`).
class StudentLeaveItem extends Equatable {
  const StudentLeaveItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.requesterName,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.reviewNote = '',
  });

  final String id;
  final String studentName;
  final String className;
  final String requesterName;
  final String startDate;
  final String endDate;
  final String reason;
  final String status;
  final String reviewNote;

  @override
  List<Object?> get props => [
    id,
    studentName,
    className,
    requesterName,
    startDate,
    endDate,
    reason,
    status,
    reviewNote,
  ];
}

/// Góp ý từ phụ huynh (`GET /parent-feedback`).
class ParentFeedbackItem extends Equatable {
  const ParentFeedbackItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.parentName,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    this.response = '',
    this.createdAt,
  });

  final String id;
  final String studentName;
  final String className;
  final String parentName;
  final String category;
  final String subject;
  final String message;
  final String status;
  final String response;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    studentName,
    className,
    parentName,
    category,
    subject,
    message,
    status,
    response,
    createdAt,
  ];
}

/// Yêu cầu cập nhật hồ sơ học sinh từ phụ huynh (`GET /student-profile-change-requests`).
class ProfileChangeRequestItem extends Equatable {
  const ProfileChangeRequestItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.requesterName,
    required this.changedFields,
    required this.status,
    this.reviewNote = '',
    this.createdAt,
  });

  final String id;
  final String studentName;
  final String className;
  final String requesterName;
  final List<String> changedFields;
  final String status;
  final String reviewNote;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, studentName, className, requesterName, changedFields, status, reviewNote, createdAt];
}

/// Tổng quan trực cổng trực tiếp cho Ban Giám hiệu (`GET /guard/dashboard`).
class GuardLiveDashboard extends Equatable {
  const GuardLiveDashboard({
    required this.date,
    required this.enrolled,
    required this.arrived,
    required this.departed,
    required this.remaining,
    required this.pickupPending,
    required this.pickupCompleted,
    required this.visitorsInside,
    required this.openIncidents,
  });

  final String date;
  final int enrolled;
  final int arrived;
  final int departed;
  final int remaining;
  final int pickupPending;
  final int pickupCompleted;
  final int visitorsInside;
  final int openIncidents;

  @override
  List<Object?> get props => [
    date,
    enrolled,
    arrived,
    departed,
    remaining,
    pickupPending,
    pickupCompleted,
    visitorsInside,
    openIncidents,
  ];
}

/// Sự cố an ninh cổng trường (`GET /guard/incidents`).
class SecurityIncidentItem extends Equatable {
  const SecurityIncidentItem({
    required this.id,
    required this.incidentDate,
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    required this.status,
    required this.reportedByName,
    this.acknowledgedAt,
    this.acknowledgedByName = '',
    this.resolutionNote = '',
    this.createdAt,
  });

  final String id;
  final String incidentDate;
  final String category;
  final String severity;
  final String location;
  final String description;
  final String status;
  final String reportedByName;
  final DateTime? acknowledgedAt;
  final String acknowledgedByName;
  final String resolutionNote;
  final DateTime? createdAt;

  bool get needsAcknowledgement =>
      status != 'closed' && (severity == 'serious' || severity == 'emergency') && acknowledgedAt == null;

  bool get canClose => status != 'closed' && !needsAcknowledgement;

  @override
  List<Object?> get props => [
    id,
    incidentDate,
    category,
    severity,
    location,
    description,
    status,
    reportedByName,
    acknowledgedAt,
    acknowledgedByName,
    resolutionNote,
    createdAt,
  ];
}
