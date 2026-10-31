import 'package:equatable/equatable.dart';
import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

/// Tham số đầu vào cho tác vụ lấy điểm danh lớp học theo ngày.
class GetClassAttendanceParams extends Equatable {
  const GetClassAttendanceParams({required this.classroomId, this.date});

  /// Mã định danh của lớp học cần xem điểm danh.
  final String classroomId;

  /// Ngày điểm danh cần truy vấn (`YYYY-MM-DD`).
  final String? date;

  @override
  List<Object?> get props => [classroomId, date];
}

/// Tác vụ nghiệp vụ: Lấy danh sách điểm danh của lớp theo ngày (`GET /api/attendance/class/:classroomId`).
///
/// Dành cho Giáo viên phụ trách lớp xem trạng thái điểm danh trong ngày.
class GetClassAttendanceUseCase {
  const GetClassAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  /// Thực thi truy vấn danh sách bản ghi điểm danh của lớp học.
  Future<List<AttendanceRecord>> call(GetClassAttendanceParams params) {
    return _repository.getClassAttendance(
      classroomId: params.classroomId,
      date: params.date,
    );
  }
}
