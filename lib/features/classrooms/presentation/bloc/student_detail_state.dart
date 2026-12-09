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
    this.transferStatus = LoadStatus.initial,
    this.transferHistory = const [],
    this.transferFailure,
    this.mutationStatus = SubmitStatus.idle,
    this.mutationFailure,
    this.mutationForbidden = false,
    bool? hasUnknownMutation,
    this.attendanceEnabled = true,
    this.nutritionEnabled = true,
    this.lastUpdated,
  }) : hasUnknownMutation =
           hasUnknownMutation ??
           (mutationStatus == SubmitStatus.failure &&
               (mutationFailure is TimeoutFailure ||
                   mutationFailure is NetworkFailure ||
                   mutationFailure is MalformedResponseFailure));

  final String? studentId;
  final LoadStatus status;
  final StudentDetail? detail;
  final Failure? failure;
  final LoadStatus attendanceStatus;
  final List<AttendanceRecord> attendanceRecords;
  final Failure? attendanceFailure;
  final LoadStatus transferStatus;
  final List<StudentTransferRecord> transferHistory;
  final Failure? transferFailure;
  final SubmitStatus mutationStatus;
  final Failure? mutationFailure;
  final bool mutationForbidden;

  /// `true` khi thao tác ghi sức khỏe/tăng trưởng/tiêm chủng gặp lỗi chưa xác minh (`HN9-007`).
  final bool hasUnknownMutation;
  final bool attendanceEnabled;
  final bool nutritionEnabled;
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
    LoadStatus? transferStatus,
    List<StudentTransferRecord>? transferHistory,
    Failure? transferFailure,
    bool clearTransferFailure = false,
    SubmitStatus? mutationStatus,
    Failure? mutationFailure,
    bool clearMutationFailure = false,
    bool? mutationForbidden,
    bool? hasUnknownMutation,
    bool? attendanceEnabled,
    bool? nutritionEnabled,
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
      transferStatus: transferStatus ?? this.transferStatus,
      transferHistory: transferHistory ?? this.transferHistory,
      transferFailure: clearTransferFailure ? null : (transferFailure ?? this.transferFailure),
      mutationStatus: mutationStatus ?? this.mutationStatus,
      mutationFailure: clearMutationFailure ? null : (mutationFailure ?? this.mutationFailure),
      mutationForbidden: mutationForbidden ?? this.mutationForbidden,
      hasUnknownMutation: hasUnknownMutation ?? this.hasUnknownMutation,
      attendanceEnabled: attendanceEnabled ?? this.attendanceEnabled,
      nutritionEnabled: nutritionEnabled ?? this.nutritionEnabled,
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
    transferStatus,
    transferHistory,
    transferFailure,
    mutationStatus,
    mutationFailure,
    mutationForbidden,
    hasUnknownMutation,
    attendanceEnabled,
    nutritionEnabled,
    lastUpdated,
  ];
}
