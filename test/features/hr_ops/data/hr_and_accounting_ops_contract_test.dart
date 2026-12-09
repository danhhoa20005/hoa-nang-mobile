import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/features/accounting_ops/data/datasources/accounting_cashbook_datasource.dart';
import 'package:school_mobile/features/accounting_ops/data/datasources/accounting_expenses_datasource.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_ops_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;

  setUp(() {
    api = _MockApiClient();
  });

  group('HrOpsRepositoryImpl — Hồ sơ nhân sự, Chống leo thang đặc quyền, Phân công & Chấm công', () {
    test('HrDirectoryRemote: chặn gán quyền principal/admin, nghỉ việc qua PUT status=resigned & đồng bộ TK', () async {
      final repo = HrOpsRepositoryImpl(api);

      when(() => api.get('/hr/departments', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'dep1', 'code': 'CM', 'name': 'Tổ Chuyên môn'},
          ],
        },
      );
      expect((await repo.getDepartments()).valueOrNull?.single.code, 'CM');

      when(
        () => api.get(
          '/hr/employees',
          query: {'status': 'active', 'departmentId': 'dep1', 'search': 'Lan'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'emp1',
              'employeeCode': 'NV01',
              'fullName': 'Cô Lan',
              'position': 'teacher',
              'salaryConfig': {
                'baseSalary': 8000000,
                'positionAllowance': 500000,
                'bankAccount': {'bankName': 'VCB', 'accountNumber': '0123456789', 'accountHolder': 'CO LAN'},
              },
            },
          ],
        },
      );
      expect(
        (await repo.getEmployees(status: 'active', departmentId: 'dep1', search: 'Lan')).valueOrNull?.single.baseSalary,
        8000000,
      );

      // Chặn HR bổ nhiệm chức danh principal / admin ngay trước khi gọi API
      final forbiddenEmp = await repo.createEmployee(
        const EmployeeDraftInput(fullName: 'Người dùng thử', position: 'principal'),
      );
      expect(forbiddenEmp.failureOrNull, isA<ForbiddenFailure>());

      final forbiddenUpdate = await repo.updateEmployee(
        'emp1',
        const EmployeeDraftInput(fullName: 'Người dùng thử', position: 'admin'),
      );
      expect(forbiddenUpdate.failureOrNull, isA<ForbiddenFailure>());

      // Tạo mới & cập nhật hợp lệ (teacher / vice_principal)
      when(() => api.post('/hr/employees', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'emp2', 'employeeCode': 'NV02', 'fullName': 'Cô Hương', 'position': 'vice_principal'},
        },
      );
      final created = await repo.createEmployee(
        const EmployeeDraftInput(
          fullName: ' Cô Hương ',
          position: 'vice_principal',
          employeeCode: ' nv02 ',
          baseSalary: 12000000,
          bankName: 'ACB',
          bankAccountNumber: '998877',
          bankAccountHolder: 'CO HUONG',
        ),
      );
      expect(created.valueOrNull?.payrollRole, 'principal');

      when(() => api.put('/hr/employees/emp2', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'emp2', 'employeeCode': 'NV02', 'fullName': 'Cô Hương', 'status': 'resigned'},
        },
      );
      expect(
        (await repo.updateEmployee(
          'emp2',
          const EmployeeDraftInput(fullName: 'Cô Hương', position: 'teacher'),
        )).isSuccess,
        isTrue,
      );

      // Nghỉ việc bắt buộc gửi PUT status='resigned' thay vì DELETE (DELETE trả 409)
      final resigned = await repo.resignEmployee('emp2', reason: ' Chuyển nơi ở ');
      expect(resigned.valueOrNull?.isResigned, isTrue);
      verifyNever(() => api.delete('/hr/employees/emp2'));

      when(() => api.get('/hr/employees/emp2/history', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'h1',
              'action': 'UPDATE_STATUS',
              'actorUsername': 'hr01',
              'before': {'status': 'active'},
              'after': {'status': 'resigned'},
            },
          ],
        },
      );
      expect((await repo.getEmployeeHistory('emp2')).valueOrNull?.single.changedFields, contains('status'));

      // Tài khoản nội bộ & HrHierarchyGuard
      when(
        () => api.get(
          '/system/accounts',
          query: {'limit': 50, 'search': null, 'role': 'teacher', 'status': 'active'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'acc1',
              'username': 'gv.lan',
              'role': 'teacher',
              'position': 'teacher',
              'profile': {'fullName': 'Cô Lan'},
            },
          ],
        },
      );
      expect((await repo.getInternalAccounts(role: 'teacher', status: 'active')).valueOrNull?.single.isActive, isTrue);

      when(() => api.post('/hr/staff-accounts/sync')).thenAnswer(
        (_) async => {
          'message': 'Đã đồng bộ',
          'data': {
            'created': [
              {'_id': 'acc2'},
            ],
            'existing': 10,
          },
        },
      );
      expect((await repo.syncStaffAccounts()).valueOrNull?.createdCount, 1);

      // Chặn HR tạo tài khoản admin hoặc principal (chức danh principal)
      expect(
        (await repo.createInternalAccount(
          const InternalAccountCreateInput(
            username: 'ht.moi',
            password: 'Password123!',
            fullName: 'HT Mới',
            role: 'principal',
            position: 'principal',
          ),
        )).failureOrNull,
        isA<ForbiddenFailure>(),
      );

      expect(
        (await repo.updateInternalAccountRole('acc1', role: 'admin', position: 'admin')).failureOrNull,
        isA<ForbiddenFailure>(),
      );

      when(() => api.post('/system/accounts', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'acc2', 'username': 'pht.huong', 'role': 'principal', 'position': 'vice_principal'},
        },
      );
      expect(
        (await repo.createInternalAccount(
          const InternalAccountCreateInput(
            username: ' pht.huong ',
            password: 'Password123!',
            fullName: ' Cô Hương ',
            role: 'principal',
            position: 'vice_principal',
            campus: 'CS1',
          ),
        )).valueOrNull?.id,
        'acc2',
      );

      when(() => api.patch('/system/accounts/acc2', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'acc2', 'username': 'pht.huong', 'role': 'principal', 'position': 'vice_principal'},
        },
      );
      expect(
        (await repo.updateInternalAccount(
          'acc2',
          const InternalAccountUpdateInput(fullName: 'Cô Hương PHT', status: 'active'),
        )).isSuccess,
        isTrue,
      );

      when(() => api.patch('/system/accounts/acc2/role', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'acc2', 'username': 'pht.huong', 'role': 'teacher', 'position': 'head_teacher'},
        },
      );
      expect(
        (await repo.updateInternalAccountRole(
          'acc2',
          role: 'teacher',
          position: 'head_teacher',
          releaseClassroomAssignments: true,
        )).isSuccess,
        isTrue,
      );

      when(() => api.delete('/system/accounts/acc2')).thenAnswer(
        (_) async => {
          'data': {'_id': 'acc2', 'username': 'pht.huong', 'status': 'inactive'},
        },
      );
      expect((await repo.deactivateInternalAccount('acc2')).valueOrNull?.isActive, isFalse);
    });

    test('HrStaffingRemote, HrAttendanceRemote & HrPayrollCommsRemote (Idempotency-Key & AnnouncementGuard)', () async {
      final repo = HrOpsRepositoryImpl(api);

      when(
        () => api.get(
          '/hr/staffing',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'date': '2026-12-08',
            'classrooms': [
              {'_id': 'c1', 'name': 'Mầm 1', 'requiredTeachers': 2, 'presentTeachers': 2},
            ],
            'shifts': [
              {'_id': 'sh1', 'name': 'Ca sáng', 'startTime': '07:00', 'endTime': '16:30'},
            ],
            'replacements': [
              {'_id': 'rp1', 'date': '2026-12-08', 'kind': 'classroom'},
            ],
          },
        },
      );
      expect((await repo.getStaffing(date: '2026-12-08')).valueOrNull?.classrooms.length, 1);

      when(() => api.get('/classrooms', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'c1', 'name': 'Mầm 1'},
          ],
        },
      );
      expect((await repo.getClassrooms()).valueOrNull?.single.id, 'c1');

      when(() => api.get('/classrooms/teacher-candidates', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'u1', 'username': 'gv.lan'},
          ],
        },
      );
      expect((await repo.getTeacherCandidates()).valueOrNull?.single.userId, 'u1');

      when(
        () => api.put('/classrooms/c1/homeroom-teacher', body: {'teacherId': 'u1'}),
      ).thenAnswer((_) async => {'success': true});
      expect((await repo.assignHomeroomTeacher('c1', teacherId: 'u1')).isSuccess, isTrue);

      when(
        () => api.put('/hr/staffing/classrooms/c1', body: any(named: 'body')),
      ).thenAnswer((_) async => {'success': true});
      expect((await repo.assignClassroomStaff('c1', homeroomTeacherId: 'u1', requiredTeachers: 2)).isSuccess, isTrue);

      when(() => api.post('/hr/staffing/shifts', body: any(named: 'body'))).thenAnswer((_) async => {'success': true});
      expect(
        (await repo.createShift(
          employeeId: 'emp1',
          name: 'Ca hành chính',
          startTime: '07:30',
          endTime: '17:00',
          weekdays: const [1, 2, 3, 4, 5],
          validFrom: '2026-12-01',
          validUntil: '2026-12-31',
        )).isSuccess,
        isTrue,
      );

      when(() => api.delete('/hr/staffing/shifts/sh1')).thenAnswer((_) async => {'success': true});
      expect((await repo.cancelShift('sh1')).isSuccess, isTrue);

      when(
        () => api.post('/hr/staffing/replacements', body: any(named: 'body')),
      ).thenAnswer((_) async => {'success': true});
      expect(
        (await repo.createReplacement(
          date: '2026-12-08',
          kind: 'classroom',
          absentEmployeeId: 'emp1',
          replacementEmployeeId: 'emp2',
          classroomId: 'c1',
          note: 'Dạy thay buổi sáng',
        )).isSuccess,
        isTrue,
      );

      when(() => api.delete('/hr/staffing/replacements/rp1')).thenAnswer((_) async => {'success': true});
      expect((await repo.cancelReplacement('rp1')).isSuccess, isTrue);

      when(
        () => api.get(
          '/students',
          query: {'search': 'An', 'classroomId': 'c1', 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'studentCode': 'HS01', 'fullName': 'Bé An'},
          ],
        },
      );
      expect((await repo.searchStudents(search: 'An', classroomId: 'c1')).valueOrNull?.single.id, 's1');

      when(() => api.get('/students/s1/transfer-history', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'tr1', 'studentId': 's1', 'fromClassName': 'Mầm 1', 'toClassName': 'Chồi 1'},
          ],
        },
      );
      expect((await repo.getStudentTransferHistory('s1')).valueOrNull?.single.id, 'tr1');

      when(
        () => api.post(
          '/students/s1/transfer',
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((inv) async {
        final headers = inv.namedArguments[#headers]! as Map<String, String>;
        expect(headers['Idempotency-Key'], 'pinned-transfer-key-123456');
        return {'success': true};
      });
      expect(
        (await repo.transferStudent(
          's1',
          toClassroomId: 'c2',
          reason: 'Lên lớp',
          effectiveDate: '2026-12-10',
          idempotencyKey: 'pinned-transfer-key-123456',
        )).isSuccess,
        isTrue,
      );

      // Attendance & Biometric
      when(
        () => api.get(
          '/timekeeping/daily',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'date': '2026-12-08', 'rows': const <Object?>[]},
        },
      );
      expect((await repo.getDailyTimekeeping('2026-12-08')).isSuccess, isTrue);

      when(
        () => api.get('/timekeeping/corrections/pending', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await repo.getPendingCorrections()).isSuccess, isTrue);

      when(
        () => api.get(
          '/timekeeping/live-events',
          query: {'limit': 15},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await repo.getLiveScanEvents()).isSuccess, isTrue);

      when(
        () => api.get(
          '/hr/leave-requests/overview',
          query: {'year': 2026, 'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'year': 2026, 'date': '2026-12-08', 'employees': const <Object?>[]},
        },
      );
      expect((await repo.getLeaveOverview(year: 2026, date: '2026-12-08')).isSuccess, isTrue);

      when(
        () => api.get(
          '/hr/leave-requests',
          query: {'year': 2026, 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await repo.getLeaveRequests(year: 2026)).isSuccess, isTrue);

      when(
        () => api.get(
          '/timekeeping/biometric-overview',
          query: {'limit': 60},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'school': {'name': 'Kindexa'},
            'kpi': {'totalDevices': 1},
          },
        },
      );
      expect((await repo.getBiometricOverview()).valueOrNull?.totalDevices, 1);

      when(() => api.get('/timekeeping/devices', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'dev1', 'deviceCode': 'HIK-01', 'name': 'Máy chấm công cổng'},
          ],
        },
      );
      expect((await repo.getBiometricDevices()).valueOrNull?.single.deviceCode, 'HIK-01');

      when(
        () => api.get('/timekeeping/devices-unmapped', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await repo.getUnmappedEvents()).isSuccess, isTrue);

      when(
        () => api.get('/timekeeping/devices/dev1/person-mappings', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await repo.getDevicePersonMappings('dev1')).isSuccess, isTrue);

      when(() => api.post('/timekeeping/devices/dev1/person-mappings', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'map1', 'deviceId': 'dev1', 'externalPersonId': '1001', 'subjectType': 'EMPLOYEE'},
        },
      );
      expect(
        (await repo.upsertDevicePersonMapping(
          'dev1',
          externalPersonId: '1001',
          subjectType: 'EMPLOYEE',
          subjectId: 'emp1',
          displayName: 'Cô Lan',
        )).valueOrNull?.id,
        'map1',
      );

      when(
        () => api.delete('/timekeeping/devices/dev1/person-mappings/map1'),
      ).thenAnswer((_) async => {'success': true});
      expect((await repo.deleteDevicePersonMapping('dev1', 'map1')).isSuccess, isTrue);

      // Payroll & Comms + HrAnnouncementGuard
      when(
        () => api.get(
          '/hr/payroll',
          query: {'month': 12, 'year': 2026},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'payrolls': [
              {'_id': 'p1', 'employeeName': 'Cô Lan', 'netSalary': 8500000},
            ],
          },
        },
      );
      expect((await repo.getPayroll(month: 12, year: 2026)).valueOrNull?.totalNet, 8500000);

      when(() => api.post('/hr/payroll/generate', body: {'month': 12, 'year': 2026})).thenAnswer(
        (_) async => {
          'message': 'Đã tạo lương nháp',
          'data': {
            'results': [
              {'_id': 'p1'},
            ],
            'errors': const <Object?>[],
          },
        },
      );
      expect((await repo.generateDraftPayroll(month: 12, year: 2026)).valueOrNull?.processedCount, 1);

      when(() => api.get('/hr/internal', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'announcements': const <Object?>[], 'timesheets': const <Object?>[], 'employees': const <Object?>[]},
        },
      );
      expect((await repo.getInternalOverview()).isSuccess, isTrue);

      // Chặn HR gửi category='directive' hoặc priority='urgent'
      expect(
        (await repo.sendInternalAnnouncement(
          const InternalAnnouncementInput(
            category: 'directive',
            priority: 'urgent',
            title: 'Chỉ đạo khẩn',
            message: 'Nội dung',
          ),
        )).failureOrNull,
        isA<ForbiddenFailure>(),
      );

      when(() => api.post('/hr/internal/announcements', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect((body['requestId']! as String).length, greaterThanOrEqualTo(16));
        expect(body['priority'], 'normal');
        return {'message': 'Đã phát thông báo'};
      });
      expect(
        (await repo.sendInternalAnnouncement(
          const InternalAnnouncementInput(
            category: 'meeting',
            priority: 'normal',
            title: 'Họp chuyên môn',
            message: 'Chiều thứ Sáu',
            roles: ['teacher'],
          ),
        )).isSuccess,
        isTrue,
      );

      when(
        () => api.post('/hr/internal/timesheets', body: {'employeeId': 'emp1', 'period': '2026-12'}),
      ).thenAnswer((_) async => {'message': 'Đã gửi bảng công'});
      expect((await repo.publishMonthlyTimesheet(employeeId: 'emp1', period: '2026-12')).isSuccess, isTrue);

      when(() => api.get('/hr/audit/options', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {
            'categories': [
              {'value': 'payroll', 'label': 'Lương'},
            ],
          },
        },
      );
      expect((await repo.getAuditOptions()).valueOrNull?.single.value, 'payroll');

      when(
        () => api.get(
          '/hr/audit',
          query: {'category': 'payroll', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'total': 1, 'page': 1, 'pageSize': 10, 'rows': const <Object?>[]},
        },
      );
      expect((await repo.getAuditLogs(category: 'payroll')).valueOrNull?.total, 1);
    });
  });

  group('AccountingExpensesDatasource & AccountingCashbookDatasource — Lương, Chi phí & Sổ quỹ', () {
    test('AccountingExpensesDatasource gắn Idempotency-Key cho chi mua sắm & chi vận hành', () async {
      final expenses = AccountingExpensesDatasource(api, idempotencyKeyGenerator: () => 'exp-idem-key-0001');

      when(
        () => api.get(
          '/hr/payroll',
          query: {'month': 12, 'year': 2026},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'payrolls': [
              {'_id': 'p1', 'baseSalary': 8000000, 'netSalary': 8500000, 'status': 'draft'},
            ],
          },
        },
      );
      expect((await expenses.getPayrollByMonth(month: 12, year: 2026)).payrolls.single.netSalary, 8500000);

      when(() => api.patch('/hr/payroll/p1/adjustments', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'p1', 'baseSalary': 8000000, 'netSalary': 8700000, 'insuranceConfirmed': true},
        },
      );
      final adjusted = await expenses.updatePayrollAdjustments(
        const PayrollAdjustmentInput(
          payrollId: 'p1',
          otherAllowance: 200000,
          insuranceDeduction: 0,
          advancePayment: 0,
          otherDeduction: 0,
          insuranceConfirmed: true,
          insuranceBasisNote: 'Đóng theo mức vùng I',
        ),
      );
      expect(adjusted.insuranceConfirmed, isTrue);

      when(() => api.patch('/hr/payroll/p1/status', body: {'status': 'reviewed'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'p1', 'baseSalary': 8000000, 'netSalary': 8700000, 'status': 'reviewed'},
        },
      );
      expect((await expenses.markPayrollReviewed('p1')).status, 'reviewed');

      when(() => api.patch('/hr/payroll/p1/status', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'p1', 'baseSalary': 8000000, 'netSalary': 8700000, 'status': 'paid'},
        },
      );
      expect(
        (await expenses.markPayrollPaid(
          const PayrollPayInput(
            payrollId: 'p1',
            paidDate: '2026-12-08',
            paymentMethod: 'bank_transfer',
            paymentReference: 'UNC-12',
          ),
        )).status,
        'paid',
      );

      // Chỉ gọi /finance/expense-orders (không gọi /procurement/orders)
      when(() => api.get('/finance/expense-orders', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'ord1', 'orderCode': 'PO-01', 'supplierName': 'Sữa Việt', 'totalAmount': 3500000},
          ],
        },
      );
      expect((await expenses.getExpenseOrders()).single.totalAmount, 3500000);

      when(
        () => api.get(
          '/finance/expenses',
          query: {'period': '12-2026', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await expenses.getPurchaseExpenses('12-2026')).items, isEmpty);

      when(
        () => api.post(
          '/finance/expenses',
          headers: {'Idempotency-Key': 'exp-idem-key-0001'},
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});
      await expenses.recordPurchaseExpense(
        const RecordPurchaseExpenseInput(
          orderId: 'ord1',
          amount: 3500000,
          paidAt: '2026-12-08',
          method: 'bank_transfer',
          documentNumber: 'PC-101',
        ),
      );

      when(
        () => api.get(
          '/finance/operating-expense-requests',
          query: {'status': 'all', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect(await expenses.getOperatingExpenseRequests(), isEmpty);

      when(
        () => api.post(
          '/finance/operating-expense-requests',
          headers: {'Idempotency-Key': 'exp-idem-key-0001'},
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});
      await expenses.createOperatingExpenseRequest(
        const CreateOperatingRequestInput(
          category: 'utilities',
          payee: 'Điện lực',
          description: 'Tiền điện T12',
          amount: 4200000,
        ),
      );

      when(
        () => api.get(
          '/finance/operating-expenses',
          query: {'month': '2026-12', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await expenses.getOperatingExpenses('2026-12')).items, isEmpty);

      when(
        () => api.post(
          '/finance/operating-expenses',
          headers: {'Idempotency-Key': 'pinned-op-exp-key'},
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});
      await expenses.recordOperatingExpense(
        const RecordOperatingExpenseInput(
          requestId: 'req1',
          paidAt: '2026-12-08',
          method: 'cash',
          documentNumber: 'PC-102',
          idempotencyKey: 'pinned-op-exp-key',
        ),
      );
    });

    test('AccountingCashbookDatasource: kỳ kế toán, lớp học tài chính, sổ quỹ, đối soát & audit payroll', () async {
      final cashbook = AccountingCashbookDatasource(api);

      when(() => api.get('/finance/accounting-period/2026-12', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'month': '2026-12', 'status': 'open', 'revision': 1},
        },
      );
      expect((await cashbook.getAccountingPeriod('2026-12')).isOpen, isTrue);

      when(
        () => api.get(
          '/reports/finance',
          query: {'period': '12-2026'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'period': '12-2026', 'totalInvoices': 30, 'totalAmount': 90000000},
        },
      );
      expect((await cashbook.getFinanceReport('12-2026')).totalAmount, 90000000);

      when(
        () => api.get(
          '/finance/procurement-overview',
          query: {'period': '12-2026'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'period': '12-2026', 'pendingEstimate': 1500000, 'orderedCommitment': 3000000},
        },
      );
      expect((await cashbook.getProcurementOverview('12-2026')).orderedCommitment, 3000000);

      when(
        () => api.get(
          '/reports/accounting-summary',
          query: {'month': '2026-12'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'month': '2026-12',
            'period': '12-2026',
            'invoicePeriod': {'billed': 90000000, 'paidToDate': 75000000},
            'cashFlow': {'tuitionIncome': 75000000, 'payrollOutflow': 45000000, 'recordedNet': 30000000},
          },
        },
      );
      expect((await cashbook.getAccountingSummary('2026-12')).totalOutflow, 45000000);

      // Kế toán gọi /finance/classrooms thay vì /classrooms
      when(() => api.get('/finance/classrooms', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'c1', 'name': 'Mầm 1'},
          ],
        },
      );
      expect((await cashbook.getFinanceClassrooms()).single.name, 'Mầm 1');

      when(
        () => api.get(
          '/finance/cashbook',
          query: {'from': '2026-12-01', 'to': '2026-12-08', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'id': 'cb1', 'source': 'tuition', 'direction': 'in', 'amount': 2500000, 'method': 'cash', 'party': 'PH'},
          ],
          'daily': [
            {
              'workDate': '2026-12-08',
              'cashIn': 2500000,
              'reconciliation': {'_id': 'rc1', 'status': 'matched', 'revision': 1, 'evidenceReference': 'BB-01'},
            },
          ],
          'overall': {'cashIn': 2500000},
        },
      );
      final snap = await cashbook.getCashbook(fromDateKey: '2026-12-01', toDateKey: '2026-12-08');
      expect(snap.entries.single.isInflow, isTrue);
      expect(snap.daily.single.reconciliationStatus, 'matched');

      when(() => api.put('/finance/cashbook/reconciliation', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect(body['changeReason'], 'Kiểm đếm lại tiền lẻ');
        return {'message': 'Đã lưu đối soát'};
      });
      expect(
        (await cashbook.saveDailyReconciliation(
          const DailyReconciliationInput(
            workDate: '2026-12-08',
            actual: CashMethodTotals(cashIn: 2500000, cashOut: 0, bankIn: 0, bankOut: 0, walletIn: 0, walletOut: 0),
            evidenceReference: ' BB-01 ',
            expectedRevision: 1,
            changeReason: ' Kiểm đếm lại tiền lẻ ',
          ),
        )).isNotEmpty,
        isTrue,
      );

      // Kế toán chỉ được gọi /hr/audit với category='payroll'
      when(
        () => api.get(
          '/hr/audit',
          query: {'category': 'payroll', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'page': 1,
            'pageSize': 10,
            'total': 1,
            'rows': [
              {'_id': 'au1', 'action': 'PAY_PAYROLL', 'actorName': 'Kế toán'},
            ],
          },
        },
      );
      expect((await cashbook.getPayrollAuditLogs()).items.single.action, 'PAY_PAYROLL');
    });
  });
}
