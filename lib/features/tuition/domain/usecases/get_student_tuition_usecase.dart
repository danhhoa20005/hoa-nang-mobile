import '../entities/tuition_invoice.dart';
import '../repositories/tuition_repository.dart';

/// Tác vụ nghiệp vụ: Tải danh sách hóa đơn học phí của học sinh (`GET /api/finance/tuition/student/:studentId`).
class GetStudentTuitionUseCase {
  const GetStudentTuitionUseCase(this._repository);

  final TuitionRepository _repository;

  /// Thực thi tải danh sách hóa đơn học phí theo [studentId].
  Future<List<TuitionInvoice>> call(String studentId) {
    return _repository.getStudentTuition(studentId.trim());
  }
}
