import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/profile_change_request.dart';
import '../repositories/profile_request_repository.dart';

class GetProfileChangeRequests {
  const GetProfileChangeRequests(this._repository);

  final ProfileRequestRepository _repository;

  Future<Result<List<ProfileChangeRequest>>> call({String? studentId, Cancellation? cancellation}) =>
      _repository.getRequests(studentId: studentId, cancellation: cancellation);
}

class CreateProfileChangeRequest {
  const CreateProfileChangeRequest(this._repository);

  final ProfileRequestRepository _repository;

  Future<Result<ProfileChangeRequest>> call({
    required String studentId,
    required Map<String, Object?> changes,
    Cancellation? cancellation,
  }) => _repository.createRequest(studentId: studentId, changes: changes, cancellation: cancellation);
}
