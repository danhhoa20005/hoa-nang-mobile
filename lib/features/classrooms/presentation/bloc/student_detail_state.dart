part of 'student_detail_bloc.dart';

final class StudentDetailState extends Equatable {
  const StudentDetailState({
    this.studentId,
    this.status = LoadStatus.initial,
    this.detail,
    this.failure,
    this.attendanceStatus = LoadStatus.initial,
    this.attendanceRecords = const [],
    this.attendanceFailure,
    this.lastUpdated,
  });

  final String? studentId;
  final LoadStatus status;
  final StudentDetail? detail;
  final Failure? failure;
  final LoadStatus attendanceStatus;
  final List<AttendanceRecord> attendanceRecords;
  final Failure? attendanceFailure;
  final DateTime? lastUpdated;

  AttendanceTally get attendanceTally => AttendanceTally.from(attendanceRecords);

  StudentDetailState copyWith({
    LoadStatus? status,
    StudentDetail? detail,
    Failure? failure,
    bool clearFailure = false,
    LoadStatus? attendanceStatus,
    List<AttendanceRecord>? attendanceRecords,
    Failure? attendanceFailure,
    bool clearAttendanceFailure = false,
    DateTime? lastUpdated,
  }) {
    return StudentDetailState(
      studentId: studentId,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      failure: clearFailure ? null : (failure ?? this.failure),
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      attendanceRecords: attendanceRecords ?? this.attendanceRecords,
      attendanceFailure: clearAttendanceFailure ? null : (attendanceFailure ?? this.attendanceFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    status,
    detail,
    failure,
    attendanceStatus,
    attendanceRecords,
    attendanceFailure,
    lastUpdated,
  ];
}
