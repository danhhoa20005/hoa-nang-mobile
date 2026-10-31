import '../entities/classroom.dart';
import '../repositories/classroom_repository.dart';

/// Tác vụ nghiệp vụ: Tải chi tiết một lớp học qua `GET /api/classrooms/:id`.
class GetClassroomDetailUseCase {
  const GetClassroomDetailUseCase(this._repository);

  final ClassroomRepository _repository;

  Future<Classroom> call(String classroomId) {
    return _repository.getClassroomDetail(classroomId);
  }
}
