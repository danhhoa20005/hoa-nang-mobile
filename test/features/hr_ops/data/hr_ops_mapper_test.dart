import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_attendance_mapper.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_directory_mapper.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_payroll_comms_mapper.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_staffing_mapper.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';

void main() {
  group('HrDirectoryMapper', () {
    test('parse HrEmployee đầy đủ gồm departmentId, userId, salaryConfig & bankAccount', () {
      final emp = HrDirectoryMapper.employeeFromJson({
        '_id': 'emp-1',
        'employeeCode': 'GV001',
        'fullName': 'Nguyễn Thị Hoa',
        'phone': '0901234567',
        'email': 'hoa@hoanang.vn',
        'idCard': '079095001234',
        'campus': 'Cơ sở chính',
        'departmentId': {'_id': 'dept-1', 'name': 'Tổ Mầm Non', 'code': 'MN'},
        'position': 'teacher',
        'payrollRole': 'teacher',
        'status': 'active',
        'contractType': 'fixed_1_year',
        'salaryConfig': {
          'baseSalary': 9500000,
          'positionAllowance': 500000,
          'lunchAllowance': 700000,
          'standardWorkDays': 26,
          'bankAccount': {'bankName': 'VCB', 'accountNumber': '0071001234567', 'accountHolder': 'NGUYEN THI HOA'},
        },
        'userId': {'_id': 'u-1', 'username': 'gv_hoa', 'role': 'teacher', 'status': 'active'},
      });

      expect(emp.id, 'emp-1');
      expect(emp.employeeCode, 'GV001');
      expect(emp.departmentId, 'dept-1');
      expect(emp.departmentName, 'Tổ Mầm Non');
      expect(emp.baseSalary, 9500000);
      expect(emp.bankName, 'VCB');
      expect(emp.bankAccountNumber, '0071001234567');
      expect(emp.linkedUserId, 'u-1');
      expect(emp.linkedUsername, 'gv_hoa');
      expect(emp.linkedRole, 'teacher');
    });

    test('parse InternalAccount & StaffAccountSyncResult khớp systemUserController/hrController', () {
      final acc = HrDirectoryMapper.internalAccountFromJson({
        '_id': 'acc-1',
        'username': 'pho_ht',
        'role': 'principal',
        'position': 'vice_principal',
        'campus': 'Cơ sở chính',
        'departmentCode': 'BGH',
        'departmentName': 'Ban Giám hiệu',
        'profile': {'fullName': 'Trần Minh Anh', 'phone': '0912345678', 'email': 'anh@hoanang.vn'},
        'status': 'active',
        'employeeId': 'PHT01',
      });
      expect(acc.role, 'principal');
      expect(acc.position, 'vice_principal');
      expect(acc.employeeCode, 'PHT01');
      expect(acc.fullName, 'Trần Minh Anh');

      final sync = HrDirectoryMapper.syncResultFromJson({
        'message': 'Đã liên kết 2 tài khoản nội bộ với hồ sơ nhân sự',
        'data': {
          'created': [
            {'_id': 'e1'},
            {'_id': 'e2'},
          ],
          'existing': 5,
        },
      });
      expect(sync.createdCount, 2);
      expect(sync.existingCount, 5);
    });

    test('employeeDraftToJson tự quy đổi payrollRole từ position', () {
      final body = HrDirectoryMapper.employeeDraftToJson(
        const EmployeeDraftInput(fullName: 'Lê Bếp', position: 'head_chef', baseSalary: 8000000),
      );
      expect(body['position'], 'head_chef');
      expect(body['payrollRole'], 'chef');
      expect((body['salaryConfig']! as Map<String, Object?>)['baseSalary'], 8000000);
    });
  });

  group('HrStaffingMapper', () {
    test('parse StaffingOverview, ClassroomOption & StudentTransferRecord', () {
      final overview = HrStaffingMapper.staffingOverviewFromJson({
        'data': {
          'date': '2026-12-03',
          'summary': {'totalClassrooms': 1, 'teacherShortages': 1, 'uncoveredShifts': 0, 'activeReplacements': 1},
          'classrooms': [
            {
              '_id': 'cls-1',
              'name': 'Lớp Mầm 1',
              'schoolYear': '2026-2027',
              'requiredTeachers': 2,
              'teachingWeekdays': [1, 2, 3, 4, 5],
              'schoolDay': true,
              'homeroomTeacherId': 'u-gv1',
              'supportTeacherIds': ['u-gv2'],
              'assigned': [
                {'_id': 'e-1', 'name': 'Cô Lan', 'absent': false},
              ],
              'replacements': const <Object?>[],
              'presentTeachers': 1,
              'missingTeachers': 1,
              'quotaStatus': 'shortage',
            },
          ],
          'shifts': [
            {
              '_id': 'sh-1',
              'employeeId': {'_id': 'e-chef', 'fullName': 'Cô Bếp', 'employeeCode': 'BEP01'},
              'role': 'chef',
              'name': 'Ca sáng bếp',
              'startTime': '06:00',
              'endTime': '14:00',
              'weekdays': [1, 2, 3, 4, 5],
              'validFrom': '2026-12-01',
              'validUntil': '2026-12-31',
            },
          ],
          'replacements': [
            {
              '_id': 'rp-1',
              'date': '2026-12-03',
              'kind': 'classroom',
              'classroomId': {'_id': 'cls-1', 'name': 'Lớp Mầm 1'},
              'absentEmployeeId': {'_id': 'e-2', 'fullName': 'Cô Mai'},
              'replacementEmployeeId': {'_id': 'e-3', 'fullName': 'Cô Thảo'},
              'note': 'Dạy thay sáng',
            },
          ],
        },
      });
      expect(overview.totalClassrooms, 1);
      expect(overview.missingTeacherTotal, 1);
      expect(overview.classrooms.first.hasShortage, isTrue);
      expect(overview.shifts.first.employeeName, 'Cô Bếp');
      expect(overview.replacements.first.replacementEmployeeName, 'Cô Thảo');

      final history = HrStaffingMapper.transferRecordFromJson({
        '_id': 'tr-1',
        'studentId': 'st-1',
        'studentName': 'Bé Minh',
        'fromClassName': 'Lớp Mầm 1',
        'toClassName': 'Lớp Chồi 1',
        'schoolYear': '2026-2027',
        'reason': 'Lên lớp đúng độ tuổi',
        'transferredByName': 'HR Hoa Nắng',
      });
      expect(history.fromClassName, 'Lớp Mầm 1');
      expect(history.toClassName, 'Lớp Chồi 1');
    });
  });

  group('HrAttendanceMapper & HrPayrollCommsMapper', () {
    test('parse DailyTimekeepingReport, BiometricOverview & DevicePersonMapping', () {
      final daily = HrAttendanceMapper.dailyReportFromJson({
        'date': '2026-12-03',
        'rows': [
          {
            'employeeId': 'e-1',
            'employeeName': 'Cô Hoa',
            'employeeCode': 'GV01',
            'role': 'teacher',
            'shift': {'name': 'Ca chính', 'startTime': '07:00', 'endTime': '17:00'},
            'record': {
              'checkInTime': '2026-12-03T00:05:00.000Z',
              'checkOutTime': null,
              'status': 'incomplete',
              'finalized': false,
            },
            'lateMinutes': 5,
            'missing': true,
          },
        ],
      });
      expect(daily.rows.length, 1);
      expect(daily.missingCount, 1);
      expect(daily.lateCount, 1);

      final bio = HrAttendanceMapper.biometricOverviewFromJson({
        'school': {'name': 'Mầm Non Hoa Nắng'},
        'kpi': {
          'totalDevices': 2,
          'totalSlotCapacity': 1000,
          'activeWithCodeCount': 35,
          'activeStaffCount': 15,
          'activeStudentCount': 20,
          'withBiometricFaceCount': 30,
          'storedOnDevicesCount': 28,
          'unmatchedOnDevicesCount': 1,
        },
        'devices': [
          {
            '_id': 'dev-1',
            'deviceCode': 'HIK-01',
            'name': 'Cổng chính',
            'campus': 'Cơ sở chính',
            'status': 'ONLINE',
            'enabled': true,
            'maxUserCapacity': 500,
            'currentStoredUsers': 28,
            'currentStoredFaces': 28,
            'unmappedCount': 1,
          },
        ],
        'quickLinkCandidates': [
          {
            'subjectType': 'EMPLOYEE',
            'subjectId': 'emp-1',
            'mappingSubjectId': 'u-1',
            'personCode': 'GV01',
            'fullName': 'Cô Hoa',
          },
        ],
      });
      expect(bio.totalDevices, 2);
      expect(bio.devices.first.unmappedCount, 1);
      expect(bio.quickLinkCandidates.first.effectiveMappingId, 'u-1');

      final mapping = HrAttendanceMapper.personMappingFromJson({
        '_id': 'map-1',
        'deviceId': 'dev-1',
        'externalPersonId': '10045',
        'subjectType': 'EMPLOYEE',
        'subjectId': 'u-1',
        'metadata': {'displayName': 'Cô Hoa', 'note': 'Sảnh A'},
        'userId': {
          '_id': 'u-1',
          'username': 'gv_hoa',
          'employeeInfo': {'employeeId': 'GV01'},
        },
      });
      expect(mapping.externalPersonId, '10045');
      expect(mapping.personCode, 'GV01');
    });

    test('parse HrPayrollReport, HrInternalOverview & HrAuditPage', () {
      final payroll = HrPayrollCommsMapper.payrollReportFromJson({
        'payrolls': [
          {
            '_id': 'pr-1',
            'employeeId': 'emp-1',
            'employeeCode': 'GV01',
            'employeeName': 'Cô Hoa',
            'position': 'teacher',
            'payrollRole': 'teacher',
            'month': 12,
            'year': 2026,
            'baseSalary': 9000000,
            'standardWorkDays': 26,
            'actualWorkDays': 25,
            'grossSalary': 9800000,
            'netSalary': 8855000,
            'deductions': {'insurance': 945000},
            'status': 'draft',
          },
        ],
        'summary': {'totalEmployees': 1, 'totalNet': 8855000, 'salaryReviewCount': 0},
      });
      expect(payroll.totalNet, 8855000);
      expect(payroll.payrolls.first.status, 'draft');

      final internal = HrPayrollCommsMapper.internalOverviewFromJson({
        'announcements': [
          {
            '_id': 'ann-1',
            'category': 'general',
            'priority': 'normal',
            'title': 'Họp định kỳ',
            'message': 'Nội dung họp tháng 12',
            'targetRoles': ['teacher'],
            'recipientIds': ['u1', 'u2'],
          },
        ],
        'timesheets': [
          {
            '_id': 'ts-1',
            'employeeId': {'_id': 'emp-1', 'fullName': 'Cô Hoa', 'employeeCode': 'GV01'},
            'period': '2026-11',
            'totalWorkdays': 25,
            'status': 'pending',
            'revision': 1,
          },
        ],
        'employees': [
          {
            '_id': 'emp-1',
            'employeeCode': 'GV01',
            'fullName': 'Cô Hoa',
            'position': 'teacher',
            'userId': {'_id': 'u1', 'role': 'teacher'},
          },
        ],
      });
      expect(internal.announcements.first.recipientCount, 2);
      expect(internal.timesheets.first.period, '2026-11');
      expect(internal.activeEmployees.first.role, 'teacher');

      final audit = HrPayrollCommsMapper.auditPageFromJson({
        'total': 12,
        'page': 1,
        'pageSize': 10,
        'rows': [
          {
            '_id': 'au-1',
            'source': 'security',
            'category': 'profile',
            'operation': 'change',
            'action': 'EMPLOYEE_UPDATED',
            'actorName': 'HR Hoa Nắng',
            'actorRole': 'hr',
            'changes': ['baseSalary'],
          },
        ],
      });
      expect(audit.hasMore, isTrue);
      expect(audit.rows.first.action, 'EMPLOYEE_UPDATED');
    });
  });
}
