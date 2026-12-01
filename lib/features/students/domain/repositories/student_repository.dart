import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/student.dart';

/// Truy cập dữ liệu học sinh. Backend tự giới hạn phạm vi theo vai trò:
/// phụ huynh chỉ thấy con liên kết, giáo viên chỉ thấy lớp được giao.
abstract interface class StudentRepository {
  /// Danh sách con đã liên kết của phụ huynh hiện tại.
  Future<Result<List<StudentSummary>>> getMyChildren({Cancellation? cancellation});

  /// Danh sách học sinh theo lớp (giáo viên), có tìm kiếm và phân trang.
  Future<Result<StudentPage>> getClassStudents({
    required String classroomId,
    String search = '',
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  });

  /// Hồ sơ chi tiết. 403/404 khi ngoài phạm vi (không suy luận dữ liệu).
  Future<Result<StudentDetail>> getStudentDetail(String studentId, {Cancellation? cancellation});
}
