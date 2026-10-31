import 'package:equatable/equatable.dart';
import '../entities/profile_change_request.dart';
import '../repositories/profile_change_repository.dart';

/// Tham số truy vấn [GetProfileChangeRequestsUseCase].
class GetProfileChangeRequestsParams extends Equatable {
  const GetProfileChangeRequestsParams({this.studentId, this.status});

  final String? studentId;
  final String? status;

  @override
  List<Object?> get props => [studentId, status];
}

/// Tác vụ nghiệp vụ: Tải danh sách yêu cầu cập nhật hồ sơ con (`GET /api/student-profile-change-requests`).
class GetProfileChangeRequestsUseCase {
  const GetProfileChangeRequestsUseCase(this._repository);

  final ProfileChangeRepository _repository;

  Future<List<ProfileChangeRequest>> call([
    GetProfileChangeRequestsParams params =
        const GetProfileChangeRequestsParams(),
  ]) {
    return _repository.getRequests(
      studentId: params.studentId,
      status: params.status,
    );
  }
}
