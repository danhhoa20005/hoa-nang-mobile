import 'package:equatable/equatable.dart';
import '../entities/profile_change_request.dart';
import '../repositories/profile_change_repository.dart';

/// Tham số gửi yêu cầu chỉnh sửa hồ sơ [CreateProfileChangeRequestUseCase].
class CreateProfileChangeRequestParams extends Equatable {
  const CreateProfileChangeRequestParams({
    required this.studentId,
    required this.changes,
  });

  final String studentId;
  final Map<String, dynamic> changes;

  @override
  List<Object?> get props => [studentId, changes];
}

/// Tác vụ nghiệp vụ: Phụ huynh gửi yêu cầu cập nhật thông tin hồ sơ con (`POST /api/student-profile-change-requests`).
class CreateProfileChangeRequestUseCase {
  const CreateProfileChangeRequestUseCase(this._repository);

  final ProfileChangeRepository _repository;

  Future<ProfileChangeRequest> call(CreateProfileChangeRequestParams params) {
    return _repository.createRequest(
      studentId: params.studentId,
      changes: params.changes,
    );
  }
}
