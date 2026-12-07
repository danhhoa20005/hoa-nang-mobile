part of 'student_health_bloc.dart';

/// Trạng thái hồ sơ sức khỏe/cơ bản học sinh đang chọn.
///
/// SECURITY: Dữ liệu sức khỏe trẻ chỉ tồn tại trong bộ nhớ của BLoC,
/// không ghi xuống đĩa và bị xóa ngay khi đổi sang trẻ khác.
final class StudentHealthState extends Equatable {
  const StudentHealthState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.detail,
    this.transferHistory = const [],
    this.transferHistoryStatus = LoadStatus.initial,
    this.transferHistoryFailure,
    this.todayHealthReport,
    this.todayHealthStatus = LoadStatus.initial,
    this.todayHealthFailure,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final StudentDetail? detail;
  final List<StudentTransferRecord> transferHistory;
  final LoadStatus transferHistoryStatus;
  final Failure? transferHistoryFailure;
  final StudentDailyReport? todayHealthReport;
  final LoadStatus todayHealthStatus;
  final Failure? todayHealthFailure;
  final Failure? failure;
  final DateTime? lastUpdated;

  StudentHealthState copyWith({
    LoadStatus? status,
    String? studentId,
    StudentDetail? detail,
    bool clearDetail = false,
    List<StudentTransferRecord>? transferHistory,
    LoadStatus? transferHistoryStatus,
    Failure? transferHistoryFailure,
    bool clearTransferHistoryFailure = false,
    StudentDailyReport? todayHealthReport,
    bool clearTodayHealthReport = false,
    LoadStatus? todayHealthStatus,
    Failure? todayHealthFailure,
    bool clearTodayHealthFailure = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return StudentHealthState(
      status: status ?? this.status,
      studentId: studentId ?? this.studentId,
      detail: clearDetail ? null : (detail ?? this.detail),
      transferHistory: transferHistory ?? this.transferHistory,
      transferHistoryStatus: transferHistoryStatus ?? this.transferHistoryStatus,
      transferHistoryFailure: clearTransferHistoryFailure
          ? null
          : (transferHistoryFailure ?? this.transferHistoryFailure),
      todayHealthReport: clearTodayHealthReport ? null : (todayHealthReport ?? this.todayHealthReport),
      todayHealthStatus: todayHealthStatus ?? this.todayHealthStatus,
      todayHealthFailure: clearTodayHealthFailure ? null : (todayHealthFailure ?? this.todayHealthFailure),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    status,
    studentId,
    detail,
    transferHistory,
    transferHistoryStatus,
    transferHistoryFailure,
    todayHealthReport,
    todayHealthStatus,
    todayHealthFailure,
    failure,
    lastUpdated,
  ];
}
