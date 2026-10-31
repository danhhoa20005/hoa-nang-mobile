import '../../domain/entities/classroom.dart';
import '../../domain/repositories/classroom_repository.dart';
import '../datasources/classroom_remote_data_source.dart';

/// Triển khai [ClassroomRepository] kết nối với [ClassroomRemoteDataSource].
class ClassroomRepositoryImpl implements ClassroomRepository {
  const ClassroomRepositoryImpl({required this._remoteDataSource});

  final ClassroomRemoteDataSource _remoteDataSource;

  @override
  Future<List<Classroom>> getAssignedClassrooms() async {
    final models = await _remoteDataSource.getAssignedClassrooms();
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<Classroom> getClassroomDetail(String classroomId) async {
    final model = await _remoteDataSource.getClassroomDetail(classroomId);
    return model.toEntity();
  }
}
