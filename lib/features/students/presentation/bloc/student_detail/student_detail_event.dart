import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của `StudentDetailBloc`.
///
/// Quản lý việc tải hồ sơ chi tiết học sinh (`GET /api/students/:id`),
/// lịch sử chuyển lớp (`GET /api/students/:id/transfer-history`) và
/// cập nhật ghi chú của Giáo viên (`PUT /api/students/:id`).
sealed class StudentDetailEvent extends Equatable {
  const StudentDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện yêu cầu nạp chi tiết hồ sơ và lịch sử chuyển lớp của một học sinh.
///
/// - **Nguồn kích hoạt**: Khi mở `StudentDetailPage` hoặc khi đổi bé đang xem.
/// - **Dữ liệu**: [studentId] là mã `_id` của học sinh cần xem.
/// - **Kết quả**: Xóa dữ liệu của học sinh trước nếu khác `studentId`, tăng
///   `requestGeneration` và phát `StudentDetailStatus.success` hoặc `failure`.
final class StudentDetailRequested extends StudentDetailEvent {
  const StudentDetailRequested(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện phát ra khi Giáo viên chỉnh sửa và nhấn "Lưu ghi chú" trên `StudentDetailForm`.
///
/// - **Dữ liệu**: [notes] là nội dung ghi chú mới (tối đa 2000 ký tự).
/// - **Kết quả**: Gọi `UpdateStudentTeacherNoteUseCase` (`PUT /api/students/:id`),
///   cập nhật hồ sơ và phát thông báo thành công.
final class StudentTeacherNoteSubmitted extends StudentDetailEvent {
  const StudentTeacherNoteSubmitted(this.notes);

  final String notes;

  @override
  List<Object?> get props => [notes];
}
