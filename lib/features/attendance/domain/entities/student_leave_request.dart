import 'package:equatable/equatable.dart';

/// Thực thể Đơn xin nghỉ học của học sinh (`GET/POST /api/attendance/leave-requests`).
///
/// Phản ánh đầy đủ thông tin khoảng ngày xin nghỉ, lý do và kết quả xét duyệt
/// từ giáo viên hoặc ban giám hiệu.
class StudentLeaveRequest extends Equatable {
  const StudentLeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classroomId,
    required this.className,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.reviewNote = '',
    this.reviewerName = '',
    this.createdAt = '',
  });

  /// Mã `_id` của đơn xin nghỉ trên MongoDB.
  final String id;

  /// Mã định danh của học sinh xin nghỉ.
  final String studentId;

  /// Họ và tên của học sinh.
  final String studentName;

  /// Mã định danh lớp học của trẻ.
  final String classroomId;

  /// Tên lớp học của trẻ.
  final String className;

  /// Ngày bắt đầu nghỉ (`YYYY-MM-DD` hoặc ISO).
  final String startDate;

  /// Ngày kết thúc nghỉ (`YYYY-MM-DD` hoặc ISO).
  final String endDate;

  /// Lý do xin nghỉ học do phụ huynh cung cấp (5–1000 ký tự).
  final String reason;

  /// Trạng thái xử lý đơn (`pending`, `approved`, `rejected`, `cancelled`).
  final String status;

  /// Ghi chú phản hồi khi giáo viên/nhà trường duyệt hoặc từ chối.
  final String reviewNote;

  /// Họ tên người duyệt đơn.
  final String reviewerName;

  /// Thời điểm tạo đơn xin nghỉ.
  final String createdAt;

  /// Nhãn tiếng Việt tương ứng với trạng thái đơn xin nghỉ.
  String get statusLabel => switch (status) {
    'pending' => 'Chờ duyệt',
    'approved' => 'Đã duyệt',
    'rejected' => 'Từ chối',
    'cancelled' => 'Đã hủy',
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    startDate,
    endDate,
    reason,
    status,
    reviewNote,
    reviewerName,
    createdAt,
  ];
}
