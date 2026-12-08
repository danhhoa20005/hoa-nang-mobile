import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/attendance_entities.dart';

/// Truy cập điểm danh học sinh. Backend tự kiểm phạm vi theo vai trò.
abstract interface class AttendanceRepository {
  /// Lịch sử điểm danh một học sinh trong khoảng ngày `YYYY-MM-DD` (tối đa 100 bản ghi).
  Future<Result<List<AttendanceRecord>>> getStudentAttendance(
    String studentId, {
    required String startDateKey,
    required String endDateKey,
    Cancellation? cancellation,
  });

  /// Bản ghi đã có của một lớp trong một ngày (giáo viên).
  Future<Result<List<AttendanceRecord>>> getClassAttendance(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  });

  /// Tạo mới bản ghi cho học sinh CHƯA có bản ghi. Server bỏ qua học sinh đã có
  /// (trả danh sách rỗng) ⇒ trả về đúng những bản ghi được tạo.
  Future<Result<List<AttendanceRecord>>> createBulk({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
    Cancellation? cancellation,
  });

  /// Cập nhật một bản ghi đã có.
  Future<Result<AttendanceRecord>> update(
    String recordId, {
    required AttendanceStatus status,
    required String note,
    Cancellation? cancellation,
  });
}
