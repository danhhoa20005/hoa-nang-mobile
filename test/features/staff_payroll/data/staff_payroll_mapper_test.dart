import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/staff_payroll/data/mappers/staff_payroll_mapper.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';

void main() {
  group('StaffPayrollMapper', () {
    test('map phiếu lương đầy đủ với allowances/deductions dạng object', () {
      final data = StaffPayrollMapper.myPayroll({
        'employee': {'_id': 'e1', 'employeeCode': 'NV01', 'fullName': 'Cô Mai', 'position': 'teacher'},
        'month': 11,
        'year': 2026,
        'payroll': {
          '_id': 'p1',
          'month': 11,
          'year': 2026,
          'baseSalary': 9500000,
          'actualWorkDays': 25.5,
          'standardWorkDays': 26,
          'overtimePay': 500000,
          'allowances': {'position': 500000, 'lunch': 700000, 'other': 200000},
          'deductions': {'insurance': 900000, 'advancePayment': 0, 'other': 100000},
          'netSalary': 10400000,
          'status': 'paid',
          'note': 'Bảng lương tháng 11/2026',
        },
      });

      expect(data.employee.id, 'e1');
      expect(data.payroll, isNotNull);
      expect(data.payroll!.baseSalary, 9500000);
      expect(data.payroll!.allowances.total, 1400000);
      expect(data.payroll!.deductions.total, 1000000);
      expect(data.payroll!.actualWorkDays, 25.5);
      expect(data.payroll!.netSalary, 10400000);
      expect(data.payroll!.status, 'paid');
    });

    test('map phiếu lương null và hỗ trợ allowances dạng số', () {
      final empty = StaffPayrollMapper.myPayroll({
        'employee': {'_id': 'e1', 'fullName': 'Cô Mai'},
        'payroll': null,
        'month': 4,
        'year': 2026,
      });
      expect(empty.payroll, isNull);

      final numeric = StaffPayrollMapper.payrollSlip({
        '_id': 'p2',
        'month': 10,
        'year': 2026,
        'baseSalary': 8000000,
        'allowances': 600000,
        'deductions': 400000,
        'netSalary': 8200000,
      });
      expect(numeric.allowances.total, 600000);
      expect(numeric.deductions.total, 400000);
    });

    test('map danh sách đơn nghỉ phép và employee._id', () {
      final data = StaffPayrollMapper.myLeaveData({
        'employee': {'_id': 'emp123', 'fullName': 'Cô Mai'},
        'requests': [
          {
            '_id': 'lr1',
            'leaveType': 'sick',
            'startDate': '2026-12-01T12:00:00.000Z',
            'endDate': '2026-12-02T12:00:00.000Z',
            'totalDays': 2,
            'reason': 'Nghỉ khám bệnh định kỳ',
            'status': 'approved',
            'approvedByName': 'Hiệu trưởng',
          },
        ],
      });

      expect(data.employee.id, 'emp123');
      expect(data.requests.single.leaveType, StaffLeaveType.sick);
      expect(data.requests.single.totalDays, 2);
      expect(data.requests.single.approvedByName, 'Hiệu trưởng');
    });

    test('DATA-02/DATA-03: từ chối lương sai kiểu/NaN, không mặc định status=confirmed và leaveType=unknown', () {
      expect(
        () => StaffPayrollMapper.payrollSlip({'_id': 'p-bad', 'baseSalary': 'abc', 'netSalary': 1000}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => StaffPayrollMapper.payrollSlip({'_id': 'p-nan', 'baseSalary': double.nan, 'netSalary': 1000}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      final noStatus = StaffPayrollMapper.payrollSlip({
        '_id': 'p-empty-status',
        'baseSalary': 5000000,
        'netSalary': 5000000,
        'actualWorkDays': double.infinity,
      });
      expect(noStatus.status, '');
      expect(noStatus.actualWorkDays, 0);

      expect(StaffLeaveType.fromApi('sabbatical'), StaffLeaveType.unknown);
      expect(StaffLeaveType.selectableValues.contains(StaffLeaveType.unknown), isFalse);
    });
  });
}
