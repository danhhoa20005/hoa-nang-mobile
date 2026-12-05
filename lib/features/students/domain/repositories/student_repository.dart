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

  /// Lịch sử chuyển lớp của học sinh (`GET /students/:id/transfer-history`).
  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(String studentId, {Cancellation? cancellation});

  /// Thêm học sinh mới vào lớp đang phụ trách (`POST /students` — theo `TEACHER_CREATE_FIELDS`).
  Future<Result<StudentDetail>> createStudent(CreateStudentInput input);

  /// Cập nhật các trường giáo viên được phép sửa (`PUT /students/:id` — `TEACHER_MUTABLE`).
  Future<Result<StudentDetail>> updateStudentByTeacher(String studentId, UpdateStudentTeacherInput input);

  /// Ghi nhận hoặc cập nhật cân đo theo tháng (`POST /students/:id/growth-records`).
  Future<Result<StudentDetail>> upsertGrowthRecord(String studentId, UpsertGrowthRecordInput input);

  /// Xóa bản ghi cân đo (`DELETE /students/:id/growth-records/:recordId`).
  Future<Result<StudentDetail>> deleteGrowthRecord(String studentId, String recordId);

  /// Thêm mũi tiêm vào sổ tiêm chủng (`POST /students/:id/vaccinations`).
  Future<Result<StudentDetail>> addVaccination(String studentId, CreateVaccinationInput input);

  /// Xóa mũi tiêm khỏi sổ tiêm chủng (`DELETE /students/:id/vaccinations/:vaxId`).
  Future<Result<StudentDetail>> deleteVaccination(String studentId, String vaxId);
}
