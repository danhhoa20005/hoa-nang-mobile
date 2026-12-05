part of 'profile_requests_bloc.dart';

/// Sự kiện tải lịch sử yêu cầu cập nhật hồ sơ của con đang chọn.
sealed class ProfileRequestsEvent extends Equatable {
  const ProfileRequestsEvent();

  @override
  List<Object?> get props => [];
}

final class ProfileRequestsLoaded extends ProfileRequestsEvent {
  const ProfileRequestsLoaded(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class ProfileRequestsRefreshed extends ProfileRequestsEvent {
  const ProfileRequestsRefreshed(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class ProfileRequestsCleared extends ProfileRequestsEvent {
  const ProfileRequestsCleared();
}
