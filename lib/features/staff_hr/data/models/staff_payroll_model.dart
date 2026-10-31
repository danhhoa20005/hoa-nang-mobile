import '../../domain/entities/staff_payroll.dart';

/// Mô hình dữ liệu Phiếu lương cá nhân (`Payroll` — `zone2_hr`).
class StaffPayrollModel {
  const StaffPayrollModel({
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

  static int _sumMap(dynamic raw) {
    if (raw is! Map<String, dynamic>) return 0;
    var sum = 0;
    for (final v in raw.values) {
      if (v is num) sum += v.toInt();
    }
    return sum;
  }

  factory StaffPayrollModel.fromJson(Map<String, dynamic> json) {
    return StaffPayrollModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      month: (json['month'] as num?)?.toInt() ?? 1,
      year: (json['year'] as num?)?.toInt() ?? 2026,
      baseSalary: (json['baseSalary'] as num?)?.toInt() ?? 0,
      standardWorkDays: (json['standardWorkDays'] as num?) ?? 26,
      actualWorkDays: (json['actualWorkDays'] as num?) ?? 0,
      totalAllowances: _sumMap(json['allowances']),
      totalDeductions: _sumMap(json['deductions']),
      overtimePay: (json['overtimePay'] as num?)?.toInt() ?? 0,
      grossSalary: (json['grossSalary'] as num?)?.toInt() ?? 0,
      netSalary: (json['netSalary'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'confirmed').toString(),
    );
  }

  StaffPayrollSlip toEntity() => StaffPayrollSlip(
    id: id,
    month: month,
    year: year,
    baseSalary: baseSalary,
    standardWorkDays: standardWorkDays,
    actualWorkDays: actualWorkDays,
    totalAllowances: totalAllowances,
    totalDeductions: totalDeductions,
    overtimePay: overtimePay,
    grossSalary: grossSalary,
    netSalary: netSalary,
    status: status,
  );
}
