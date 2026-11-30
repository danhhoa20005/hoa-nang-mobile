import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/leave_request.dart';

/// Hợp đồng truy cập đơn xin nghỉ học (`/attendance/leave-requests`).
abstract interface class LeaveRequestRepository {
  Future<Result<List<LeaveRequest>>> getLeaveRequests({String? status, Cancellation? cancellation});

  /// Gửi đơn xin nghỉ mới (chỉ phụ huynh). Không retry (mutation).
  Future<Result<LeaveRequest>> submitLeaveRequest(LeaveRequestDraft draft);
}
