import '../entities/student_detail.dart';
import '../repositories/student_repository.dart';

/// Tác vụ nghiệp vụ: Tải hồ sơ chi tiết của một học sinh qua `GET /api/students/:id`.
class GetStudentDetailUseCase {
  const GetStudentDetailUseCase(this._repository);

  final StudentRepository _repository;

  Future<StudentDetail> call(String studentId) {
    return _repository.getStudentDetail(studentId);
  }
}
