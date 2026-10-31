import 'package:equatable/equatable.dart';
import '../../domain/entities/staff_leave_request.dart';
import '../../domain/entities/staff_payroll.dart';

/// Trạng thái tải dữ liệu Nhân sự Cá nhân (`P3-02`).
enum StaffHrStatus { initial, loading, success, failure }

/// Trạng thái của `StaffHrBloc` quản lý đơn xin nghỉ phép nhân sự và phiếu lương cá nhân.
final class StaffHrState extends Equatable {
  const StaffHrState({
    this.status = StaffHrStatus.initial,
    this.employee,
    this.leaveRequests = const [],
    this.payroll,
    required this.selectedMonth,
    required this.selectedYear,
    this.draftLeaveType = 'annual',
    required this.draftStartDate,
    required this.draftEndDate,
    this.isSubmitting = false,
    this.requestGeneration = 0,
    this.errorMessage,
    this.actionMessage,
  });

  final StaffHrStatus status;
  final StaffEmployeeSummary? employee;
  final List<StaffLeaveRequestItem> leaveRequests;
  final StaffPayrollSlip? payroll;
  final int selectedMonth;
  final int selectedYear;
  final String draftLeaveType;
  final String draftStartDate;
  final String draftEndDate;
  final bool isSubmitting;
  final int requestGeneration;
  final String? errorMessage;
  final String? actionMessage;

  StaffHrState copyWith({
    StaffHrStatus? status,
    StaffEmployeeSummary? employee,
    List<StaffLeaveRequestItem>? leaveRequests,
    StaffPayrollSlip? payroll,
    bool clearPayroll = false,
    int? selectedMonth,
    int? selectedYear,
    String? draftLeaveType,
    String? draftStartDate,
    String? draftEndDate,
    bool? isSubmitting,
    int? requestGeneration,
    String? errorMessage,
    String? actionMessage,
    bool clearError = false,
    bool clearAction = false,
  }) {
    return StaffHrState(
      status: status ?? this.status,
      employee: employee ?? this.employee,
      leaveRequests: leaveRequests ?? this.leaveRequests,
      payroll: clearPayroll ? null : (payroll ?? this.payroll),
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      draftLeaveType: draftLeaveType ?? this.draftLeaveType,
      draftStartDate: draftStartDate ?? this.draftStartDate,
      draftEndDate: draftEndDate ?? this.draftEndDate,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage: clearAction ? null : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    employee,
    leaveRequests,
    payroll,
    selectedMonth,
    selectedYear,
    draftLeaveType,
    draftStartDate,
    draftEndDate,
    isSubmitting,
    requestGeneration,
    errorMessage,
    actionMessage,
  ];
}
