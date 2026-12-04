import 'package:equatable/equatable.dart';

/// Hồ sơ nhân sự tối thiểu gắn với tài khoản giáo viên.
class StaffEmployeeInfo extends Equatable {
  const StaffEmployeeInfo({
    required this.id,
    required this.fullName,
    this.employeeCode = '',
    this.position = '',
    this.payrollRole = '',
  });

  final String id;
  final String fullName;
  final String employeeCode;
  final String position;
  final String payrollRole;

  @override
  List<Object?> get props => [id, fullName, employeeCode, position, payrollRole];
}

/// Chi tiết phụ cấp trên phiếu lương (VND nguyên).
class PayrollAllowances extends Equatable {
  const PayrollAllowances({this.position = 0, this.lunch = 0, this.other = 0});

  final int position;
  final int lunch;
  final int other;

  int get total => position + lunch + other;

  @override
  List<Object?> get props => [position, lunch, other];
}

/// Chi tiết khấu trừ trên phiếu lương (VND nguyên).
class PayrollDeductions extends Equatable {
  const PayrollDeductions({this.insurance = 0, this.advancePayment = 0, this.other = 0});

  final int insurance;
  final int advancePayment;
  final int other;

  int get total => insurance + advancePayment + other;

  @override
  List<Object?> get props => [insurance, advancePayment, other];
}

/// Phiếu lương cá nhân một kỳ tháng/năm (`GET /hr/my-payroll`).
///
/// SECURITY: Dữ liệu tài chính cá nhân chỉ tồn tại trong bộ nhớ, tuyệt đối không lưu đĩa.
class PayrollSlip extends Equatable {
  const PayrollSlip({
    required this.id,
    required this.month,
    required this.year,
    required this.baseSalary,
    required this.netSalary,
    required this.actualWorkDays,
    required this.standardWorkDays,
    this.allowances = const PayrollAllowances(),
    this.deductions = const PayrollDeductions(),
    this.overtimePay = 0,
    this.overtimeMinutes = 0,
    this.grossSalary = 0,
    this.status = 'confirmed',
    this.note = '',
    this.paymentMethod = '',
    this.paymentReference = '',
    this.paidAt,
  });

  final String id;
  final int month;
  final int year;
  final int baseSalary;
  final int netSalary;
  final double actualWorkDays;
  final double standardWorkDays;
  final PayrollAllowances allowances;
  final PayrollDeductions deductions;
  final int overtimePay;
  final int overtimeMinutes;
  final int grossSalary;
  final String status;
  final String note;
  final String paymentMethod;
  final String paymentReference;
  final DateTime? paidAt;

  @override
  List<Object?> get props => [
    id,
    month,
    year,
    baseSalary,
    netSalary,
    actualWorkDays,
    standardWorkDays,
    allowances,
    deductions,
    overtimePay,
    overtimeMinutes,
    grossSalary,
    status,
    note,
    paymentMethod,
    paymentReference,
    paidAt,
  ];
}

/// Phản hồi tổng hợp của `/hr/my-payroll?month=&year=`.
class MyPayrollData extends Equatable {
  const MyPayrollData({required this.employee, required this.month, required this.year, this.payroll});

  final StaffEmployeeInfo employee;
  final PayrollSlip? payroll;
  final int month;
  final int year;

  @override
  List<Object?> get props => [employee, payroll, month, year];
}

/// Loại đơn xin nghỉ phép nhân sự khớp chính xác enum backend `LeaveRequest.js`.
enum StaffLeaveType {
  annual('annual'),
  sick('sick'),
  maternity('maternity'),
  personal('personal'),
  unpaid('unpaid'),
  compensatory('compensatory'),
  unknown('unknown');

  const StaffLeaveType(this.apiValue);

  final String apiValue;

  /// Các loại nghỉ hợp lệ cho biểu mẫu tạo đơn (không gồm `unknown`).
  static const List<StaffLeaveType> selectableValues = [annual, sick, maternity, personal, unpaid, compensatory];

  static StaffLeaveType fromApi(String? value) {
    for (final item in selectableValues) {
      if (item.apiValue == value) return item;
    }
    return StaffLeaveType.unknown;
  }
}

/// Một đơn xin nghỉ phép cá nhân (`GET /hr/my-leave-requests`).
class StaffLeaveRequest extends Equatable {
  const StaffLeaveRequest({
    required this.id,
    required this.leaveType,
    this.startDate,
    this.endDate,
    this.totalDays = 0,
    this.reason = '',
    this.status = 'pending',
    this.approvedByName = '',
    this.rejectionReason = '',
    this.createdAt,
  });

  final String id;
  final StaffLeaveType leaveType;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalDays;
  final String reason;
  final String status;
  final String approvedByName;
  final String rejectionReason;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    leaveType,
    startDate,
    endDate,
    totalDays,
    reason,
    status,
    approvedByName,
    rejectionReason,
    createdAt,
  ];
}

/// Phản hồi của `/hr/my-leave-requests`.
class MyStaffLeaveData extends Equatable {
  const MyStaffLeaveData({required this.employee, this.requests = const []});

  final StaffEmployeeInfo employee;
  final List<StaffLeaveRequest> requests;

  @override
  List<Object?> get props => [employee, requests];
}

/// Đầu vào gửi đơn nghỉ phép mới (`POST /hr/leave-requests`).
class CreateStaffLeaveInput extends Equatable {
  const CreateStaffLeaveInput({
    required this.employeeId,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  final String employeeId;
  final StaffLeaveType leaveType;

  /// `YYYY-MM-DD`.
  final String startDate;

  /// `YYYY-MM-DD`.
  final String endDate;
  final String reason;

  @override
  List<Object?> get props => [employeeId, leaveType, startDate, endDate, reason];
}
