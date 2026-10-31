import '../entities/classroom.dart';
import '../repositories/classroom_repository.dart';

/// Tác vụ nghiệp vụ: Tải danh sách lớp học được phân công của Giáo viên
/// qua `GET /api/classrooms`.
class GetAssignedClassroomsUseCase {
  const GetAssignedClassroomsUseCase(this._repository);

  final ClassroomRepository _repository;

  Future<List<Classroom>> call() {
    return _repository.getAssignedClassrooms();
  }
}
