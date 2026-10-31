import '../../domain/entities/profile_change_request.dart';
import '../../domain/repositories/profile_change_repository.dart';
import '../datasources/profile_change_remote_data_source.dart';

/// Triển khai [ProfileChangeRepository] kết nối với [ProfileChangeRemoteDataSource].
class ProfileChangeRepositoryImpl implements ProfileChangeRepository {
  const ProfileChangeRepositoryImpl({required this.remoteDataSource});

  final ProfileChangeRemoteDataSource remoteDataSource;

  @override
  Future<List<ProfileChangeRequest>> getRequests({
    String? studentId,
    String? status,
  }) async {
    final models = await remoteDataSource.getRequests(
      studentId: studentId,
      status: status,
    );
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<ProfileChangeRequest> createRequest({
    required String studentId,
    required Map<String, dynamic> changes,
  }) async {
    final model = await remoteDataSource.createRequest(
      studentId: studentId,
      changes: changes,
    );
    return model.toEntity();
  }
}
