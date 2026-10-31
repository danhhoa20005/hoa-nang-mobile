import 'package:equatable/equatable.dart';

/// Lớp cơ sở cho mọi sự kiện của `StaffHrBloc` (`P3-02`).
sealed class StaffHrEvent extends Equatable {
  const StaffHrEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện: Yêu cầu tải hồ sơ nhân sự, danh sách đơn nghỉ phép và phiếu lương theo kỳ.
/// - Nguồn kích hoạt: `StaffHrOverviewPage` khởi tạo hoặc người dùng kéo làm mới trên `StaffHrOverviewForm`.
/// - Dữ liệu truyền vào: [month] và [year] tùy chọn (mặc định là tháng/năm hiện tại).
/// - Hệ quả: Gọi `GetMyStaffLeaveRequestsUseCase` và `GetMyPayrollUseCase`, cập nhật `StaffHrState`.
final class StaffHrOverviewRequested extends StaffHrEvent {
  const StaffHrOverviewRequested({this.month, this.year});

  final int? month;
  final int? year;

  @override
  List<Object?> get props => [month, year];
}

/// Sự kiện: Người dùng chọn loại nghỉ phép hoặc khoảng ngày nghỉ trên `CreateStaffLeaveForm`.
/// - Nguồn kích hoạt: Dropdown loại nghỉ hoặc `AppDateSelectorButton` trên `CreateStaffLeaveForm`.
/// - Dữ liệu truyền vào: [leaveType], [startDate], [endDate].
/// - Hệ quả: Cập nhật cấu hình biểu mẫu tạo đơn nghỉ trong `StaffHrState`.
final class StaffLeaveDraftUpdated extends StaffHrEvent {
  const StaffLeaveDraftUpdated({this.leaveType, this.startDate, this.endDate});

  final String? leaveType;
  final String? startDate;
  final String? endDate;

  @override
  List<Object?> get props => [leaveType, startDate, endDate];
}

/// Sự kiện: Nhân sự gửi đơn xin nghỉ phép mới lên Ban giám hiệu phê duyệt.
/// - Nguồn kích hoạt: Nút "Gửi đơn xin nghỉ phép" trên `CreateStaffLeaveForm`.
/// - Dữ liệu truyền vào: [employeeId] và [reason] (5–500 ký tự).
/// - Hệ quả: Thực thi `CreateStaffLeaveRequestUseCase`, phát `actionMessage` khi thành công.
final class StaffLeaveRequestSubmitted extends StaffHrEvent {
  const StaffLeaveRequestSubmitted({
    required this.employeeId,
    required this.reason,
  });

  final String employeeId;
  final String reason;

  @override
  List<Object?> get props => [employeeId, reason];
}
