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
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final StudentDetail? detail;
  final Failure? failure;
  final DateTime? lastUpdated;

  StudentHealthState copyWith({
    LoadStatus? status,
    String? studentId,
    StudentDetail? detail,
    bool clearDetail = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return StudentHealthState(
      status: status ?? this.status,
      studentId: studentId ?? this.studentId,
      detail: clearDetail ? null : (detail ?? this.detail),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, detail, failure, lastUpdated];
}
