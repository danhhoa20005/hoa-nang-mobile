import 'package:equatable/equatable.dart';

/// Tập hợp các sự kiện của [StudentAttendanceBloc] phục vụ tra cứu lịch sử điểm danh của học sinh.
///
/// Mọi thao tác chọn học sinh hoặc lọc khoảng ngày trên [StudentAttendanceForm]
/// đều phát sự kiện kế thừa từ lớp này.
sealed class StudentAttendanceEvent extends Equatable {
  const StudentAttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện khởi tạo hoặc chuyển đổi học sinh cần xem lịch sử điểm danh.
///
/// - **Nguồn kích hoạt**: Phát ra khi mở [StudentAttendancePage] hoặc khi phụ huynh đổi con.
/// - **Dữ liệu truyền vào**: [studentId] là mã học sinh; [startDate], [endDate] là khoảng ngày lọc (`YYYY-MM-DD`).
/// - **Kết quả mong đợi**: Xóa ngay dữ liệu của học sinh cũ, tăng `requestGeneration` và gọi
///   `GetStudentAttendanceUseCase` để nạp danh sách điểm danh mới.
final class StudentAttendanceStarted extends StudentAttendanceEvent {
  const StudentAttendanceStarted({
    required this.studentId,
    this.startDate,
    this.endDate,
  });

  /// Mã định danh của học sinh cần xem lịch sử điểm danh.
  final String studentId;

  /// Ngày bắt đầu lọc (`YYYY-MM-DD`, tùy chọn).
  final String? startDate;

  /// Ngày kết thúc lọc (`YYYY-MM-DD`, tùy chọn).
  final String? endDate;

  @override
  List<Object?> get props => [studentId, startDate, endDate];
}

/// Sự kiện thay đổi khoảng ngày lọc lịch sử điểm danh trên [AttendanceDateFilterBar].
///
/// - **Nguồn kích hoạt**: Người dùng chọn lại từ ngày / đến ngày trên [StudentAttendanceForm].
/// - **Dữ liệu truyền vào**: [startDate] và [endDate] định dạng `YYYY-MM-DD`.
/// - **Kết quả mong đợi**: Cập nhật bộ lọc ngày trong [StudentAttendanceState] và gọi lại
///   `GetStudentAttendanceUseCase` cho học sinh đang chọn.
final class StudentAttendanceDateRangeChanged extends StudentAttendanceEvent {
  const StudentAttendanceDateRangeChanged({this.startDate, this.endDate});

  /// Ngày bắt đầu lọc (`YYYY-MM-DD`).
  final String? startDate;

  /// Ngày kết thúc lọc (`YYYY-MM-DD`).
  final String? endDate;

  @override
  List<Object?> get props => [startDate, endDate];
}

/// Sự kiện làm mới lại danh sách lịch sử điểm danh hiện tại.
///
/// - **Nguồn kích hoạt**: Người dùng kéo làm mới (`RefreshIndicator`) hoặc nhấn nút "Thử lại" trên [AppErrorView].
/// - **Dữ liệu truyền vào**: Giữ nguyên `activeStudentId`, `startDate`, `endDate` hiện hành.
/// - **Kết quả mong đợi**: Gọi lại `GetStudentAttendanceUseCase` và cập nhật trạng thái màn hình.
final class StudentAttendanceRefreshed extends StudentAttendanceEvent {
  const StudentAttendanceRefreshed();
}
