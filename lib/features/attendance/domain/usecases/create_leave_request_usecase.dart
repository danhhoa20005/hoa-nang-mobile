import 'package:equatable/equatable.dart';
import '../entities/student_leave_request.dart';
import '../repositories/attendance_repository.dart';

/// Tham số đầu vào cho tác vụ tạo đơn xin nghỉ học mới.
class CreateLeaveRequestParams extends Equatable {
  const CreateLeaveRequestParams({
    required this.studentId,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  /// Mã định danh của học sinh xin nghỉ.
  final String studentId;

  /// Ngày bắt đầu nghỉ (`YYYY-MM-DD`).
  final String startDate;

  /// Ngày kết thúc nghỉ (`YYYY-MM-DD`).
  final String endDate;

  /// Lý do xin nghỉ học (5–1000 ký tự).
  final String reason;

  @override
  List<Object?> get props => [studentId, startDate, endDate, reason];
}

/// Tác vụ nghiệp vụ: Phụ huynh gửi đơn xin nghỉ học mới (`POST /api/attendance/leave-requests`).
///
/// Mỗi `UseCase` đặt trong 1 tệp độc lập theo quy tắc `R04`.
class CreateLeaveRequestUseCase {
  const CreateLeaveRequestUseCase(this._repository);

  final AttendanceRepository _repository;

  /// Thực thi gửi đơn xin nghỉ học lên máy chủ.
  Future<StudentLeaveRequest> call(CreateLeaveRequestParams params) {
    return _repository.createLeaveRequest(
      studentId: params.studentId,
      startDate: params.startDate,
      endDate: params.endDate,
      reason: params.reason.trim(),
    );
  }
}
