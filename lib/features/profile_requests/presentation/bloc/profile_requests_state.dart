part of 'profile_requests_bloc.dart';

/// Trạng thái danh sách yêu cầu cập nhật hồ sơ học sinh.
final class ProfileRequestsState extends Equatable {
  const ProfileRequestsState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.requests = const [],
    this.currentStudent,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final List<ProfileChangeRequest> requests;
  final StudentDetail? currentStudent;
  final Failure? failure;
  final DateTime? lastUpdated;

  ProfileRequestsState copyWith({
    LoadStatus? status,
    String? studentId,
    List<ProfileChangeRequest>? requests,
    StudentDetail? currentStudent,
    bool clearCurrentStudent = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return ProfileRequestsState(
      status: status ?? this.status,
      studentId: studentId ?? this.studentId,
      requests: requests ?? this.requests,
      currentStudent: clearCurrentStudent ? null : (currentStudent ?? this.currentStudent),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, requests, currentStudent, failure, lastUpdated];
}
