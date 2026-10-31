import 'package:equatable/equatable.dart';

/// Tập hợp các sự kiện của [LeaveRequestBloc] phục vụ danh sách đơn xin nghỉ
/// và biểu mẫu tạo đơn xin nghỉ học mới.
sealed class LeaveRequestEvent extends Equatable {
  const LeaveRequestEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện nạp danh sách đơn xin nghỉ học từ máy chủ.
///
/// - **Nguồn kích hoạt**: Khi mở [LeaveRequestListPage], đổi con hoặc kéo làm mới danh sách.
/// - **Dữ liệu truyền vào**: [studentId] (mã con đang chọn, tùy chọn) và [statusFilter] (`pending`, `approved`, `rejected`).
/// - **Kết quả mong đợi**: Xóa danh sách cũ nếu đổi học sinh, tăng `requestGeneration` và gọi
///   `GetLeaveRequestsUseCase` để cập nhật [LeaveRequestState.requests].
final class LeaveRequestsLoaded extends LeaveRequestEvent {
  const LeaveRequestsLoaded({this.studentId, this.statusFilter});

  /// Mã học sinh cần lọc đơn xin nghỉ (nếu xem theo từng con).
  final String? studentId;

  /// Trạng thái đơn cần lọc (`pending`, `approved`, `rejected` hoặc `null` cho tất cả).
  final String? statusFilter;

  @override
  List<Object?> get props => [studentId, statusFilter];
}

/// Sự kiện thay đổi bộ lọc trạng thái đơn xin nghỉ trên [LeaveRequestListForm].
///
/// - **Nguồn kích hoạt**: Người dùng nhấn chọn chip trạng thái (`Tất cả`, `Chờ duyệt`, `Đã duyệt`, `Từ chối`).
/// - **Dữ liệu truyền vào**: [statusFilter] là mã trạng thái hoặc `null`.
/// - **Kết quả mong đợi**: Tải lại danh sách đơn xin nghỉ theo trạng thái mới.
final class LeaveRequestStatusFilterChanged extends LeaveRequestEvent {
  const LeaveRequestStatusFilterChanged(this.statusFilter);

  /// Mã trạng thái lọc mới (`pending`, `approved`, `rejected` hoặc `null`).
  final String? statusFilter;

  @override
  List<Object?> get props => [statusFilter];
}

/// Sự kiện chọn ngày bắt đầu nghỉ trên [CreateLeaveRequestForm].
///
/// - **Nguồn kích hoạt**: Phụ huynh chọn ngày bắt đầu từ hộp thoại chọn ngày.
/// - **Dữ liệu truyền vào**: [startDate] định dạng `YYYY-MM-DD`.
/// - **Kết quả mong đợi**: Cập nhật [LeaveRequestState.startDate] và xóa lỗi cũ.
final class LeaveRequestStartDateChanged extends LeaveRequestEvent {
  const LeaveRequestStartDateChanged(this.startDate);

  /// Ngày bắt đầu nghỉ (`YYYY-MM-DD`).
  final String startDate;

  @override
  List<Object?> get props => [startDate];
}

/// Sự kiện chọn ngày kết thúc nghỉ trên [CreateLeaveRequestForm].
///
/// - **Nguồn kích hoạt**: Phụ huynh chọn ngày kết thúc từ hộp thoại chọn ngày.
/// - **Dữ liệu truyền vào**: [endDate] định dạng `YYYY-MM-DD`.
/// - **Kết quả mong đợi**: Cập nhật [LeaveRequestState.endDate] và xóa lỗi cũ.
final class LeaveRequestEndDateChanged extends LeaveRequestEvent {
  const LeaveRequestEndDateChanged(this.endDate);

  /// Ngày kết thúc nghỉ (`YYYY-MM-DD`).
  final String endDate;

  @override
  List<Object?> get props => [endDate];
}

/// Sự kiện thay đổi nội dung lý do xin nghỉ học trên [CreateLeaveRequestForm].
///
/// - **Nguồn kích hoạt**: Phụ huynh gõ vào ô nhập lý do xin nghỉ.
/// - **Dữ liệu truyền vào**: [reason] là chuỗi lý do (yêu cầu 5–1000 ký tự).
/// - **Kết quả mong đợi**: Cập nhật [LeaveRequestState.reason] và xóa thông báo lỗi cũ.
final class LeaveRequestReasonChanged extends LeaveRequestEvent {
  const LeaveRequestReasonChanged(this.reason);

  /// Lý do xin nghỉ học.
  final String reason;

  @override
  List<Object?> get props => [reason];
}

/// Sự kiện gửi biểu mẫu tạo đơn xin nghỉ học mới lên máy chủ.
///
/// - **Nguồn kích hoạt**: Phụ huynh nhấn nút "Gửi đơn xin nghỉ" trên [CreateLeaveRequestForm].
/// - **Dữ liệu truyền vào**: [studentId] của học sinh xin nghỉ.
/// - **Kết quả mong đợi**: Kiểm tra khoảng ngày có ít nhất 1 ngày học (Thứ Hai – Thứ Sáu) và
///   lý do 5–1000 ký tự, sau đó gọi `CreateLeaveRequestUseCase` (`POST /api/attendance/leave-requests`).
final class LeaveRequestSubmitted extends LeaveRequestEvent {
  const LeaveRequestSubmitted({required this.studentId});

  /// Mã định danh học sinh xin nghỉ.
  final String studentId;

  @override
  List<Object?> get props => [studentId];
}
