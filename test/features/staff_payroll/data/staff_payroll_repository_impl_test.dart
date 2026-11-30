import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/staff_payroll/data/repositories/staff_payroll_repository_impl.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late StaffPayrollRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = StaffPayrollRepositoryImpl(client);
  });

  group('StaffPayrollRepositoryImpl', () {
    test('getMyPayroll truyền đúng month/year và trả kết quả', () async {
      when(
        () => client.get(
          ApiEndpoints.myPayroll,
          query: {'month': 11, 'year': 2026},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'employee': {'_id': 'e1', 'fullName': 'Cô Mai'},
            'payroll': {'_id': 'p1', 'baseSalary': 9000000, 'netSalary': 9500000, 'status': 'paid'},
            'month': 11,
            'year': 2026,
          },
        },
      );

      final result = await repo.getMyPayroll(month: 11, year: 2026);
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.payroll!.netSalary, 9500000);
    });

    test('createLeaveRequest gửi đủ employeeId + leaveType + startDate + endDate + reason', () async {
      when(
        () => client.post(
          ApiEndpoints.staffLeaveRequests,
          body: {
            'employeeId': 'e1',
            'leaveType': 'personal',
            'startDate': '2026-12-03',
            'endDate': '2026-12-04',
            'reason': 'Giải quyết việc gia đình',
          },
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'_id': 'lr1', 'leaveType': 'personal', 'reason': 'Giải quyết việc gia đình', 'status': 'pending'},
        },
      );

      final result = await repo.createLeaveRequest(
        const CreateStaffLeaveInput(
          employeeId: 'e1',
          leaveType: StaffLeaveType.personal,
          startDate: '2026-12-03',
          endDate: '2026-12-04',
          reason: ' Giải quyết việc gia đình ',
        ),
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.id, 'lr1');
    });

    test('getMyLeaveRequests trả Failure khi ApiClient ném AppException', () async {
      when(
        () => client.get(ApiEndpoints.myStaffLeaveRequests, cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(NotFoundFailure(message: 'Chưa liên kết hồ sơ nhân sự')));

      final result = await repo.getMyLeaveRequests();
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });
}
