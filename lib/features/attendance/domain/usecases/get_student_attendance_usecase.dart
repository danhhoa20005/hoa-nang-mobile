import 'package:equatable/equatable.dart';
import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

/// Tham số đầu vào cho tác vụ tra cứu lịch sử điểm danh của học sinh.
class GetStudentAttendanceParams extends Equatable {
  const GetStudentAttendanceParams({
    required this.studentId,
    this.startDate,
    this.endDate,
  });

  /// Mã định danh của học sinh cần xem điểm danh.
  final String studentId;

  /// Ngày bắt đầu lọc (`YYYY-MM-DD`).
  final String? startDate;

  /// Ngày kết thúc lọc (`YYYY-MM-DD`).
  final String? endDate;

  @override
  List<Object?> get props => [studentId, startDate, endDate];
}

/// Tác vụ nghiệp vụ: Lấy lịch sử điểm danh của một học sinh (`GET /api/attendance/student/:studentId`).
///
/// Mỗi `UseCase` đặt trong 1 tệp độc lập theo quy tắc `R04`.
class GetStudentAttendanceUseCase {
  const GetStudentAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  /// Thực thi truy vấn lịch sử điểm danh của học sinh theo khoảng thời gian.
  Future<List<AttendanceRecord>> call(GetStudentAttendanceParams params) {
    return _repository.getStudentAttendance(
      studentId: params.studentId,
      startDate: params.startDate,
      endDate: params.endDate,
    );
  }
}
