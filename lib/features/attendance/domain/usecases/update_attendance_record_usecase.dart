import 'package:equatable/equatable.dart';
import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

/// Tham số đầu vào cho tác vụ cập nhật một bản ghi điểm danh đã tồn tại.
class UpdateAttendanceRecordParams extends Equatable {
  const UpdateAttendanceRecordParams({
    required this.recordId,
    required this.status,
    this.note,
  });

  /// Mã `_id` của bản ghi điểm danh cần cập nhật.
  final String recordId;

  /// Trạng thái điểm danh mới (`present`, `late`, `absent`, `absent_permission`).
  final String status;

  /// Ghi chú điểm danh cập nhật (tùy chọn).
  final String? note;

  @override
  List<Object?> get props => [recordId, status, note];
}

/// Tác vụ nghiệp vụ: Cập nhật bản ghi điểm danh của học sinh (`PUT /api/attendance/:id`).
///
/// Sử dụng khi học sinh đã được điểm danh trong ngày và Giáo viên cần đổi trạng thái hoặc ghi chú.
class UpdateAttendanceRecordUseCase {
  const UpdateAttendanceRecordUseCase(this._repository);

  final AttendanceRepository _repository;

  /// Thực thi cập nhật bản ghi điểm danh trên máy chủ.
  Future<AttendanceRecord> call(UpdateAttendanceRecordParams params) {
    return _repository.updateAttendanceRecord(
      recordId: params.recordId,
      status: params.status,
      note: params.note,
    );
  }
}
