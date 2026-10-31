import 'package:equatable/equatable.dart';
import '../../../../students/domain/entities/student_summary.dart';

/// Tập hợp các sự kiện của [ClassAttendanceBloc] phục vụ nghiệp vụ điểm danh lớp theo ngày.
///
/// Dành cho Giáo viên thao tác trên [ClassAttendanceForm].
sealed class ClassAttendanceEvent extends Equatable {
  const ClassAttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện khởi tạo hoặc chuyển đổi lớp học cần điểm danh.
///
/// - **Nguồn kích hoạt**: Khi mở [ClassAttendancePage] hoặc khi giáo viên đổi lớp đang xem.
/// - **Dữ liệu truyền vào**: [classroomId] là mã lớp, [date] là ngày làm việc (`YYYY-MM-DD`),
///   [roster] là danh sách [StudentSummary] của lớp.
/// - **Kết quả mong đợi**: Xóa ngay dữ liệu lớp cũ, tăng `requestGeneration`, gọi
///   `GetClassAttendanceUseCase` và ghép kết quả với [roster] thành bảng điểm danh.
final class ClassAttendanceStarted extends ClassAttendanceEvent {
  const ClassAttendanceStarted({
    required this.classroomId,
    this.date,
    this.roster = const [],
  });

  /// Mã định danh lớp học.
  final String classroomId;

  /// Ngày điểm danh (`YYYY-MM-DD`). Nếu bỏ trống sẽ lấy ngày làm việc hiện tại.
  final String? date;

  /// Danh sách học sinh của lớp để khởi tạo bảng nháp điểm danh.
  final List<StudentSummary> roster;

  @override
  List<Object?> get props => [classroomId, date, roster];
}

/// Sự kiện đổi ngày điểm danh trên thanh lọc ngày của [ClassAttendanceForm].
///
/// - **Nguồn kích hoạt**: Giáo viên chọn ngày khác trên [AttendanceDateFilterBar].
/// - **Dữ liệu truyền vào**: [date] định dạng `YYYY-MM-DD`.
/// - **Kết quả mong đợi**: Tải lại danh sách điểm danh của lớp ứng với ngày mới.
final class ClassAttendanceDateChanged extends ClassAttendanceEvent {
  const ClassAttendanceDateChanged(this.date);

  /// Ngày điểm danh mới (`YYYY-MM-DD`).
  final String date;

  @override
  List<Object?> get props => [date];
}

/// Sự kiện thay đổi trạng thái điểm danh của một học sinh trên [StudentAttendanceRow].
///
/// - **Nguồn kích hoạt**: Giáo viên nhấn chọn `Có mặt`, `Đi muộn`, `Nghỉ có phép` hoặc `Vắng` trên dòng học sinh.
/// - **Dữ liệu truyền vào**: [studentId] và [status] (`present`, `late`, `absent`, `absent_permission`).
/// - **Kết quả mong đợi**: Cập nhật trạng thái của học sinh tương ứng trong [ClassAttendanceState.items].
final class ClassAttendanceStudentStatusChanged extends ClassAttendanceEvent {
  const ClassAttendanceStudentStatusChanged({
    required this.studentId,
    required this.status,
  });

  /// Mã định danh của học sinh được đổi trạng thái.
  final String studentId;

  /// Trạng thái điểm danh mới.
  final String status;

  @override
  List<Object?> get props => [studentId, status];
}

/// Sự kiện thay đổi ghi chú điểm danh của một học sinh trên [StudentAttendanceRow].
///
/// - **Nguồn kích hoạt**: Giáo viên nhập ghi chú cho học sinh trên bảng điểm danh.
/// - **Dữ liệu truyền vào**: [studentId] và chuỗi [note].
/// - **Kết quả mong đợi**: Cập nhật ghi chú của học sinh trong [ClassAttendanceState.items].
final class ClassAttendanceStudentNoteChanged extends ClassAttendanceEvent {
  const ClassAttendanceStudentNoteChanged({
    required this.studentId,
    required this.note,
  });

  /// Mã định danh của học sinh.
  final String studentId;

  /// Nội dung ghi chú điểm danh.
  final String note;

  @override
  List<Object?> get props => [studentId, note];
}

/// Sự kiện gửi lưu bảng điểm danh của lớp lên máy chủ.
///
/// - **Nguồn kích hoạt**: Giáo viên nhấn nút "Lưu điểm danh" trên [ClassAttendanceForm].
/// - **Kết quả mong đợi**: Gọi `SubmitBulkAttendanceUseCase` (`POST /api/attendance/bulk`) cho học sinh
///   chưa có bản ghi và `UpdateAttendanceRecordUseCase` (`PUT /api/attendance/:id`) cho học sinh đã có bản ghi.
final class ClassAttendanceSubmitted extends ClassAttendanceEvent {
  const ClassAttendanceSubmitted();
}
