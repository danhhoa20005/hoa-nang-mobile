import '../entities/attendance_draft_item.dart';
import '../entities/attendance_record.dart';
import '../entities/student_leave_request.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Điểm danh và Đơn xin nghỉ (`attendance`).
///
/// Tầng `domain` và `presentation` chỉ giao tiếp thông qua hợp đồng này,
/// hoàn toàn độc lập với chi tiết kết nối HTTP hay cấu trúc JSON của máy chủ.
abstract interface class AttendanceRepository {
  /// Lấy lịch sử điểm danh của một học sinh theo khoảng ngày (`GET /api/attendance/student/:studentId`).
  Future<List<AttendanceRecord>> getStudentAttendance({
    required String studentId,
    String? startDate,
    String? endDate,
  });

  /// Lấy danh sách điểm danh của một lớp học theo ngày (`GET /api/attendance/class/:classroomId`).
  Future<List<AttendanceRecord>> getClassAttendance({
    required String classroomId,
    String? date,
  });

  /// Gửi điểm danh hàng loạt cho các học sinh trong lớp (`POST /api/attendance/bulk`).
  Future<List<AttendanceRecord>> submitBulkAttendance({
    required String classroomId,
    required String attendDate,
    required List<AttendanceDraftItem> items,
  });

  /// Cập nhật trạng thái hoặc ghi chú cho một bản ghi điểm danh đã tồn tại (`PUT /api/attendance/:id`).
  Future<AttendanceRecord> updateAttendanceRecord({
    required String recordId,
    required String status,
    String? note,
  });

  /// Lấy danh sách đơn xin nghỉ học theo phạm vi quyền (`GET /api/attendance/leave-requests`).
  Future<List<StudentLeaveRequest>> getLeaveRequests({String? status});

  /// Tạo mới đơn xin nghỉ học cho con đã liên kết (`POST /api/attendance/leave-requests`).
  Future<StudentLeaveRequest> createLeaveRequest({
    required String studentId,
    required String startDate,
    required String endDate,
    required String reason,
  });
}
