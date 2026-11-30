part of 'my_payroll_bloc.dart';

/// Trạng thái phiếu lương cá nhân theo kỳ tháng/năm (chỉ trong bộ nhớ).
final class MyPayrollState extends Equatable {
  const MyPayrollState({
    this.status = LoadStatus.initial,
    required this.month,
    required this.year,
    this.employee,
    this.payroll,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final int month;
  final int year;
  final StaffEmployeeInfo? employee;
  final PayrollSlip? payroll;
  final Failure? failure;
  final DateTime? lastUpdated;

  MyPayrollState copyWith({
    LoadStatus? status,
    int? month,
    int? year,
    StaffEmployeeInfo? employee,
    PayrollSlip? payroll,
    bool clearPayroll = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return MyPayrollState(
      status: status ?? this.status,
      month: month ?? this.month,
      year: year ?? this.year,
      employee: employee ?? this.employee,
      payroll: clearPayroll ? null : (payroll ?? this.payroll),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, month, year, employee, payroll, failure, lastUpdated];
}
