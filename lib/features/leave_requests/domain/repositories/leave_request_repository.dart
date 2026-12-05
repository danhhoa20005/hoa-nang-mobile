import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/leave_request.dart';

/// Hợp đồng truy cập đơn xin nghỉ học (`/attendance/leave-requests`).
abstract interface class LeaveRequestRepository {
  Future<Result<List<LeaveRequest>>> getLeaveRequests({String? status, Cancellation? cancellation});

  /// Gửi đơn xin nghỉ mới (chỉ phụ huynh). Không retry (mutation).
  Future<Result<LeaveRequest>> submitLeaveRequest(LeaveRequestDraft draft);

  /// Hủy đơn xin nghỉ đang chờ duyệt (`PATCH /attendance/leave-requests/:id/cancel`).
  Future<Result<void>> cancelLeaveRequest(String id);

  /// Đọc nhanh map `studentId -> rawAttendanceStatus` của lớp trong ngày [dateKey] (`yyyy-MM-dd`)
  /// để đối chiếu với đơn xin nghỉ trên màn giáo viên.
  Future<Result<Map<String, String>>> getClassAttendanceStatuses({
    required String classroomId,
    required String dateKey,
    Cancellation? cancellation,
  });
}
