import '../../../../shared/models/paginated_result.dart';
import '../entities/student_detail.dart';
import '../entities/student_summary.dart';
import '../entities/student_transfer_record.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Học sinh (`students`).
abstract interface class StudentRepository {
  /// Lấy danh sách học sinh có phân trang (`GET /api/students`).
  ///
  /// - Với `parent`: máy chủ tự động lọc theo `parentInfo.studentIds`.
  /// - Với `teacher`: lọc theo lớp được phân công hoặc [classroomId] truyền vào.
  Future<PaginatedResult<StudentSummary>> getStudents({
    String? classroomId,
    String? search,
    String? status,
    int page = 1,
    int limit = 20,
  });

  /// Lấy hồ sơ chi tiết của một học sinh (`GET /api/students/:id`).
  Future<StudentDetail> getStudentDetail(String studentId);

  /// Cập nhật ghi chú học sinh dành cho Giáo viên (`PUT /api/students/:id` với `notes`).
  Future<StudentDetail> updateStudentTeacherNote({
    required String studentId,
    required String notes,
  });

  /// Lấy lịch sử chuyển lớp của học sinh (`GET /api/students/:id/transfer-history`).
  Future<List<StudentTransferRecord>> getStudentTransferHistory(
    String studentId,
  );
}
