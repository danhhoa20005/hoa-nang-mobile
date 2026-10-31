import 'package:equatable/equatable.dart';

/// Thực thể Phiếu lương cá nhân chỉ đọc (`Payroll` — `GET /api/hr/my-payroll`).
class StaffPayrollSlip extends Equatable {
  const StaffPayrollSlip({
    required this.id,
    required this.month,
    required this.year,
    required this.baseSalary,
    required this.standardWorkDays,
    required this.actualWorkDays,
    required this.totalAllowances,
    required this.totalDeductions,
    required this.overtimePay,
    required this.grossSalary,
    required this.netSalary,
    required this.status,
  });

  final String id;
  final int month;
  final int year;
  final int baseSalary;
  final num standardWorkDays;
  final num actualWorkDays;
  final int totalAllowances;
  final int totalDeductions;
  final int overtimePay;
  final int grossSalary;
  final int netSalary;
  final String status;

  String get periodLabel => '${month.toString().padLeft(2, '0')}/$year';

  String get statusLabel => switch (status) {
    'paid' => 'Đã chi trả',
    'confirmed' => 'Đã xác nhận',
    'reviewed' => 'Đã đối soát',
    _ => 'Bản nháp',
  };

  @override
  List<Object?> get props => [
    id,
    month,
    year,
    baseSalary,
    standardWorkDays,
    actualWorkDays,
    totalAllowances,
    totalDeductions,
    overtimePay,
    grossSalary,
    netSalary,
    status,
  ];
}
