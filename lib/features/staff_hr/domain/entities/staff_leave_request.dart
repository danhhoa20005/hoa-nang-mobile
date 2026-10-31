import 'package:equatable/equatable.dart';

/// Hồ sơ nhân viên rút gọn đã liên kết với tài khoản đăng nhập (`Employee`).
class StaffEmployeeSummary extends Equatable {
  const StaffEmployeeSummary({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    this.position = '',
  });

  final String id;
  final String employeeCode;
  final String fullName;
  final String position;

  @override
  List<Object?> get props => [id, employeeCode, fullName, position];
}

/// Thực thể Đơn xin nghỉ phép của nhân sự (`LeaveRequest` — `zone2_hr`).
class StaffLeaveRequestItem extends Equatable {
  const StaffLeaveRequestItem({
    required this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.rejectionReason = '',
  });

  final String id;
  final String leaveType;
  final String startDate;
  final String endDate;
  final num totalDays;
  final String reason;
  final String status;
  final String rejectionReason;

  String get leaveTypeLabel => switch (leaveType) {
    'annual' => 'Nghỉ phép năm',
    'sick' => 'Nghỉ ốm',
    'maternity' => 'Nghỉ thai sản',
    'personal' => 'Việc riêng có lương',
    'unpaid' => 'Nghỉ không lương',
    'compensatory' => 'Nghỉ bù',
    _ => leaveType,
  };

  String get statusLabel => switch (status) {
    'approved' => 'Đã duyệt',
    'rejected' => 'Từ chối',
    _ => 'Chờ duyệt',
  };

  @override
  List<Object?> get props => [
    id,
    leaveType,
    startDate,
    endDate,
    totalDays,
    reason,
    status,
    rejectionReason,
  ];
}

/// Tổng hợp hồ sơ nhân sự và danh sách đơn xin nghỉ phép cá nhân (`GET /api/hr/my-leave-requests`).
class MyStaffLeaveOverview extends Equatable {
  const MyStaffLeaveOverview({required this.employee, required this.requests});

  final StaffEmployeeSummary employee;
  final List<StaffLeaveRequestItem> requests;

  @override
  List<Object?> get props => [employee, requests];
}
