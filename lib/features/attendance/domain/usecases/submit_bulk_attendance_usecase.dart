import 'package:equatable/equatable.dart';
import '../entities/attendance_draft_item.dart';
import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

/// Tham số đầu vào cho tác vụ gửi điểm danh hàng loạt của lớp học.
class SubmitBulkAttendanceParams extends Equatable {
  const SubmitBulkAttendanceParams({
    required this.classroomId,
    required this.attendDate,
    required this.items,
  });

  /// Mã định danh của lớp học được điểm danh.
  final String classroomId;

  /// Ngày điểm danh (`YYYY-MM-DD`).
  final String attendDate;

  /// Danh sách học sinh và trạng thái điểm danh cần gửi.
  final List<AttendanceDraftItem> items;

  @override
  List<Object?> get props => [classroomId, attendDate, items];
}

/// Tác vụ nghiệp vụ: Gửi điểm danh hàng loạt cho lớp học (`POST /api/attendance/bulk`).
///
/// Lưu mới các bản ghi điểm danh cho những học sinh chưa có điểm danh trong ngày.
class SubmitBulkAttendanceUseCase {
  const SubmitBulkAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  /// Thực thi gửi danh sách điểm danh hàng loạt lên máy chủ.
  Future<List<AttendanceRecord>> call(SubmitBulkAttendanceParams params) {
    return _repository.submitBulkAttendance(
      classroomId: params.classroomId,
      attendDate: params.attendDate,
      items: params.items,
    );
  }
}
