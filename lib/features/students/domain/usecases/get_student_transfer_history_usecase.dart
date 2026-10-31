import '../entities/student_transfer_record.dart';
import '../repositories/student_repository.dart';

/// Tác vụ nghiệp vụ: Lấy lịch sử chuyển lớp của học sinh
/// qua `GET /api/students/:id/transfer-history`.
class GetStudentTransferHistoryUseCase {
  const GetStudentTransferHistoryUseCase(this._repository);

  final StudentRepository _repository;

  Future<List<StudentTransferRecord>> call(String studentId) {
    return _repository.getStudentTransferHistory(studentId);
  }
}
