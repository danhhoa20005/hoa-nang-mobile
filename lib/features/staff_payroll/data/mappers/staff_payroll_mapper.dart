import '../../../../core/network/api_response.dart';
import '../../domain/entities/staff_payroll_entities.dart';

/// Mapper DTO cho `/hr/my-payroll`, `/hr/my-leave-requests`, `/hr/leave-requests`.
abstract final class StaffPayrollMapper {
  static StaffEmployeeInfo employee(JsonMap json) {
    return StaffEmployeeInfo(
      id: json.id('_id') ?? '',
      fullName: json.strOr('fullName'),
      employeeCode: json.strOr('employeeCode'),
      position: json.strOr('position'),
      payrollRole: json.strOr('payrollRole'),
    );
  }

  static MyPayrollData myPayroll(JsonMap data) {
    final empJson = data.obj('employee') ?? const <String, Object?>{};
    final slipJson = data.obj('payroll');
    final month = data.intOr('month');
    final year = data.intOr('year');
    return MyPayrollData(
      employee: employee(empJson),
      payroll: slipJson == null ? null : payrollSlip(slipJson, fallbackMonth: month, fallbackYear: year),
      month: month,
      year: year,
    );
  }

  static PayrollSlip payrollSlip(JsonMap json, {int fallbackMonth = 0, int fallbackYear = 0}) {
    return PayrollSlip(
      id: json.id('_id') ?? '',
      month: json.intOr('month', fallbackMonth),
      year: json.intOr('year', fallbackYear),
      baseSalary: json.intOr('baseSalary'),
      netSalary: json.intOr('netSalary'),
      actualWorkDays: _toDouble(json['actualWorkDays'], 0),
      standardWorkDays: _toDouble(json['standardWorkDays'], 26),
      allowances: _allowances(json['allowances']),
      deductions: _deductions(json['deductions']),
      overtimePay: json.intOr('overtimePay'),
      overtimeMinutes: json.intOr('overtimeMinutes'),
      grossSalary: json.intOr('grossSalary'),
      status: json.strOr('status', 'confirmed'),
      note: json.strOr('note'),
      paymentMethod: json.strOr('paymentMethod'),
      paymentReference: json.strOr('paymentReference'),
      paidAt: json.dateTime('paidAt'),
    );
  }

  static MyStaffLeaveData myLeaveData(JsonMap data) {
    final empJson = data.obj('employee') ?? const <String, Object?>{};
    final requests = data.objList('requests').map(leaveRequest).toList(growable: false);
    return MyStaffLeaveData(employee: employee(empJson), requests: requests);
  }

  static StaffLeaveRequest leaveRequest(JsonMap json) {
    return StaffLeaveRequest(
      id: json.id('_id') ?? '',
      leaveType: StaffLeaveType.fromApi(json.str('leaveType')),
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
      totalDays: _toDouble(json['totalDays'], 0),
      reason: json.strOr('reason'),
      status: json.strOr('status', 'pending'),
      approvedByName: json.strOr('approvedByName'),
      rejectionReason: json.strOr('rejectionReason'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static PayrollAllowances _allowances(Object? raw) {
    if (raw is num) return PayrollAllowances(other: raw.round());
    if (raw is Map<String, Object?>) {
      return PayrollAllowances(position: raw.intOr('position'), lunch: raw.intOr('lunch'), other: raw.intOr('other'));
    }
    return const PayrollAllowances();
  }

  static PayrollDeductions _deductions(Object? raw) {
    if (raw is num) return PayrollDeductions(other: raw.round());
    if (raw is Map<String, Object?>) {
      return PayrollDeductions(
        insurance: raw.intOr('insurance'),
        advancePayment: raw.intOr('advancePayment'),
        other: raw.intOr('other'),
      );
    }
    return const PayrollDeductions();
  }

  static double _toDouble(Object? raw, double fallback) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw) ?? fallback;
    return fallback;
  }
}
