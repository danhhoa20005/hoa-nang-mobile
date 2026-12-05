import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/leave_request.dart';
import '../repositories/leave_request_repository.dart';

/// Tải danh sách đơn xin nghỉ và lọc phía client theo bé (phụ huynh) hoặc lớp (giáo viên).
///
/// NOTE: Backend `GET /attendance/leave-requests` không có tham số `studentId`/`classroomId`
/// nên lọc phía client đảm bảo đúng phạm vi đang chọn.
class GetLeaveRequests {
  const GetLeaveRequests(this._repository);

  final LeaveRequestRepository _repository;

  Future<Result<List<LeaveRequest>>> call({String? studentId, String? classroomId, Cancellation? cancellation}) async {
    final result = await _repository.getLeaveRequests(cancellation: cancellation);
    return result.map((items) {
      if (studentId != null && studentId.isNotEmpty) {
        return items.where((item) => item.studentId == studentId).toList(growable: false);
      }
      if (classroomId != null && classroomId.isNotEmpty) {
        return items.where((item) => item.classroomId == classroomId).toList(growable: false);
      }
      return items;
    });
  }
}

/// Kiểm tra điều kiện hợp lệ theo giờ trường trước khi gửi đơn xin nghỉ mới.
class SubmitLeaveRequest {
  SubmitLeaveRequest(this._repository, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final LeaveRequestRepository _repository;
  final DateTime Function() _clock;

  Future<Result<LeaveRequest>> call(LeaveRequestDraft draft) async {
    final trimmed = LeaveRequestDraft(
      studentId: draft.studentId,
      startDate: LeaveRequestDraft.dateOnly(draft.startDate),
      endDate: LeaveRequestDraft.dateOnly(draft.endDate),
      reason: draft.reason.trim(),
    );
    final schoolToday = SchoolTime.toSchool(_clock());
    if (!trimmed.isValidFor(schoolToday)) return const Result.failure(ValidationFailure());
    return _repository.submitLeaveRequest(trimmed);
  }
}

/// Hủy đơn xin nghỉ đang ở trạng thái chờ duyệt của phụ huynh.
class CancelLeaveRequest {
  const CancelLeaveRequest(this._repository);

  final LeaveRequestRepository _repository;

  Future<Result<void>> call(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return Future.value(const Result.failure(ValidationFailure()));
    return _repository.cancelLeaveRequest(trimmed);
  }
}
