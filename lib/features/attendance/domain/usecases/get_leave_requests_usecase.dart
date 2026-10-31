import '../entities/student_leave_request.dart';
import '../repositories/attendance_repository.dart';

/// Tác vụ nghiệp vụ: Lấy danh sách đơn xin nghỉ học (`GET /api/attendance/leave-requests`).
///
/// Hỗ trợ lọc theo trạng thái (`pending`, `approved`, `rejected`, `cancelled`) nếu cần.
class GetLeaveRequestsUseCase {
  const GetLeaveRequestsUseCase(this._repository);

  final AttendanceRepository _repository;

  /// Thực thi lấy danh sách đơn xin nghỉ thuộc phạm vi quyền của người dùng hiện tại.
  Future<List<StudentLeaveRequest>> call({String? status}) {
    return _repository.getLeaveRequests(status: status);
  }
}
