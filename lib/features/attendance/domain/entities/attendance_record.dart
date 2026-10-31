import 'package:equatable/equatable.dart';

/// Thực thể bản ghi điểm danh của học sinh từ máy chủ.
///
/// Đại diện cho một lần điểm danh theo ngày của trẻ tại lớp học,
/// hỗ trợ cả màn hình lịch sử điểm danh của Phụ huynh và điểm danh lớp của Giáo viên.
class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classroomId,
    required this.className,
    required this.attendDate,
    required this.attendanceDateKey,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.note = '',
    this.recordedByName = '',
  });

  /// Mã `_id` của bản ghi điểm danh trên MongoDB.
  final String id;

  /// Mã định danh của học sinh được điểm danh.
  final String studentId;

  /// Họ và tên của học sinh.
  final String studentName;

  /// Mã định danh của lớp học.
  final String classroomId;

  /// Tên hiển thị của lớp học.
  final String className;

  /// Thời điểm điểm danh gốc (ISO 8601 hoặc `YYYY-MM-DD`).
  final String attendDate;

  /// Khóa ngày chuẩn hóa dạng `YYYY-MM-DD` theo múi giờ nhà trường.
  final String attendanceDateKey;

  /// Trạng thái điểm danh (`present`, `late`, `absent`, `absent_permission`).
  final String status;

  /// Thời gian đến lớp (nếu có).
  final String? checkInTime;

  /// Thời gian ra về (nếu có).
  final String? checkOutTime;

  /// Ghi chú điểm danh của giáo viên.
  final String note;

  /// Họ tên người thực hiện điểm danh.
  final String recordedByName;

  /// Nhãn tiếng Việt tương ứng với trạng thái điểm danh.
  String get statusLabel => switch (status) {
    'present' => 'Có mặt',
    'late' => 'Đi muộn',
    'absent' => 'Vắng không phép',
    'absent_permission' => 'Nghỉ có phép',
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    attendDate,
    attendanceDateKey,
    status,
    checkInTime,
    checkOutTime,
    note,
    recordedByName,
  ];
}
