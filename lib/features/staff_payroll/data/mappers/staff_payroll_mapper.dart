import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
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
      baseSalary: json.requireNonNegativeMoney('baseSalary'),
      netSalary: json.requireNonNegativeMoney('netSalary'),
      actualWorkDays: _toDouble(json['actualWorkDays'], 0),
      standardWorkDays: _toDouble(json['standardWorkDays'], 26),
      allowances: _allowances(json['allowances']),
      deductions: _deductions(json['deductions']),
      overtimePay: json.optionalNonNegativeMoney('overtimePay'),
      overtimeMinutes: json.intOr('overtimeMinutes'),
      grossSalary: json.optionalNonNegativeMoney('grossSalary'),
      status: json.strOr('status'),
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
    if (raw == null) return const PayrollAllowances();
    if (raw is num) {
      if (!raw.isFinite || raw < 0) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid monetary value for field allowances'));
      }
      return PayrollAllowances(other: raw.round());
    }
    if (raw is Map<String, Object?>) {
      return PayrollAllowances(
        position: raw.optionalNonNegativeMoney('position'),
        lunch: raw.optionalNonNegativeMoney('lunch'),
        other: raw.optionalNonNegativeMoney('other'),
      );
    }
    throw const AppException(MalformedResponseFailure(message: 'Invalid monetary value for field allowances'));
  }

  static PayrollDeductions _deductions(Object? raw) {
    if (raw == null) return const PayrollDeductions();
    if (raw is num) {
      if (!raw.isFinite || raw < 0) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid monetary value for field deductions'));
      }
      return PayrollDeductions(other: raw.round());
    }
    if (raw is Map<String, Object?>) {
      return PayrollDeductions(
        insurance: raw.optionalNonNegativeMoney('insurance'),
        advancePayment: raw.optionalNonNegativeMoney('advancePayment'),
        other: raw.optionalNonNegativeMoney('other'),
      );
    }
    throw const AppException(MalformedResponseFailure(message: 'Invalid monetary value for field deductions'));
  }

  static double _toDouble(Object? raw, double fallback) {
    if (raw == null) return fallback;
    if (raw is num) {
      return raw.isFinite && raw >= 0 ? raw.toDouble() : fallback;
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return fallback;
      final parsed = double.tryParse(trimmed);
      return parsed != null && parsed.isFinite && parsed >= 0 ? parsed : fallback;
    }
    return fallback;
  }
}
