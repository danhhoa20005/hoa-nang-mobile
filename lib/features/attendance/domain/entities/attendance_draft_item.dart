import 'package:equatable/equatable.dart';
import 'attendance_record.dart';

/// Thực thể nháp điểm danh của từng học sinh trên bảng điểm danh lớp theo ngày.
///
/// Cho phép Giáo viên thay đổi trạng thái hoặc ghi chú trước khi gửi hàng loạt
/// (`POST /api/attendance/bulk`) hoặc cập nhật bản ghi đã tồn tại (`PUT /api/attendance/:id`).
class AttendanceDraftItem extends Equatable {
  const AttendanceDraftItem({
    required this.studentId,
    required this.studentName,
    this.studentCode = '',
    this.status = 'present',
    this.note = '',
    this.existingRecordId,
  });

  /// Tạo mục nháp trực tiếp từ bản ghi điểm danh đã có trên máy chủ.
  factory AttendanceDraftItem.fromRecord(AttendanceRecord record) {
    return AttendanceDraftItem(
      studentId: record.studentId,
      studentName: record.studentName,
      status: record.status,
      note: record.note,
      existingRecordId: record.id,
    );
  }

  /// Mã định danh của học sinh.
  final String studentId;

  /// Họ và tên học sinh.
  final String studentName;

  /// Mã học sinh (`HS-YYYY-XXXXXX`).
  final String studentCode;

  /// Trạng thái điểm danh đang chọn (`present`, `late`, `absent`, `absent_permission`).
  final String status;

  /// Ghi chú điểm danh cho học sinh trong ngày.
  final String note;

  /// Mã bản ghi điểm danh đã có trên máy chủ trong ngày (nếu đã điểm danh trước đó).
  final String? existingRecordId;

  /// Kiểm tra học sinh này đã có bản ghi điểm danh trên máy chủ hay chưa.
  bool get hasExistingRecord =>
      existingRecordId != null && existingRecordId!.isNotEmpty;

  /// Đồng bộ lại trạng thái và mã bản ghi sau khi lưu thành công trên máy chủ.
  AttendanceDraftItem applySavedRecord(AttendanceRecord? saved) {
    if (saved == null || saved.id.isEmpty) return this;
    return copyWith(
      status: saved.status,
      note: saved.note,
      existingRecordId: saved.id,
    );
  }

  /// Tạo bản sao với trạng thái, ghi chú hoặc mã bản ghi cập nhật.
  AttendanceDraftItem copyWith({
    String? status,
    String? note,
    String? existingRecordId,
  }) {
    return AttendanceDraftItem(
      studentId: studentId,
      studentName: studentName,
      studentCode: studentCode,
      status: status ?? this.status,
      note: note ?? this.note,
      existingRecordId: existingRecordId ?? this.existingRecordId,
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    studentCode,
    status,
    note,
    existingRecordId,
  ];
}
