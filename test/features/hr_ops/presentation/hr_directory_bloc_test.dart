import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';

class _MockHrOpsRepository extends Mock implements HrOpsRepository {}

const _teacherEmp = HrEmployee(
  id: 'emp-1',
  employeeCode: 'GV01',
  fullName: 'Cô Lan Anh',
  position: 'teacher',
  payrollRole: 'teacher',
  status: 'active',
  phone: '0901234567',
  email: 'lan@hoanang.vn',
  idCard: '079095001234',
  baseSalary: 9500000,
);

const _principalEmp = HrEmployee(
  id: 'emp-ht',
  employeeCode: 'HT01',
  fullName: 'Cô Hiệu Trưởng',
  position: 'principal',
  payrollRole: 'principal',
  status: 'active',
  linkedUserId: 'u-ht',
  linkedRole: 'principal',
);

const _ownHrAccount = InternalAccount(
  id: 'u-hr-self',
  username: 'hr_self',
  role: 'hr',
  position: 'hr',
  fullName: 'Nhân sự Tự Thân',
  status: 'active',
);

void main() {
  late _MockHrOpsRepository repo;

  setUp(() {
    repo = _MockHrOpsRepository();
    when(() => repo.getEmployees()).thenAnswer((_) async => const Result.success([_teacherEmp, _principalEmp]));
    when(
      () => repo.getDepartments(),
    ).thenAnswer((_) async => const Result.success([HrDepartment(id: 'd1', code: 'MN', name: 'Tổ Mầm Non')]));
    when(() => repo.getInternalAccounts()).thenAnswer((_) async => const Result.success([_ownHrAccount]));
  });

  group('HrDirectoryBloc', () {
    blocTest<HrDirectoryBloc, HrDirectoryState>(
      'tải danh bạ thành công, mặc định che thông tin nhạy cảm và đổi trạng thái privacy',
      build: () => HrDirectoryBloc(repo),
      act: (bloc) async {
        bloc.add(const HrDirectoryStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrDirectoryPrivacyToggled());
        bloc.add(const HrDirectoryPrivacyHidden());
      },
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.employees.length, 2);
        expect(bloc.state.activeCount, 2);
        expect(bloc.state.privacyRevealed, isFalse);
      },
    );

    blocTest<HrDirectoryBloc, HrDirectoryState>(
      'cho nghỉ việc gọi repo.resignEmployee (PUT status=resigned) cho giáo viên hợp lệ',
      setUp: () {
        when(() => repo.resignEmployee('emp-1', reason: any(named: 'reason'))).thenAnswer(
          (_) async => const Result.success(
            HrEmployee(
              id: 'emp-1',
              employeeCode: 'GV01',
              fullName: 'Cô Lan Anh',
              position: 'teacher',
              payrollRole: 'teacher',
              status: 'resigned',
            ),
          ),
        );
      },
      build: () => HrDirectoryBloc(repo),
      act: (bloc) => bloc.add(const HrEmployeeResigned(employee: _teacherEmp, currentUserId: 'u-hr-self')),
      verify: (bloc) {
        verify(() => repo.resignEmployee('emp-1', reason: '')).called(1);
        expect(bloc.state.submitStatus, SubmitStatus.success);
      },
    );

    blocTest<HrDirectoryBloc, HrDirectoryState>(
      'Hierarchy Guard chặn cho nghỉ việc Hiệu trưởng và chặn vô hiệu hóa chính mình',
      build: () => HrDirectoryBloc(repo),
      act: (bloc) {
        bloc.add(const HrEmployeeResigned(employee: _principalEmp, currentUserId: 'u-hr-self'));
        bloc.add(const HrAccountDeactivated(account: _ownHrAccount, currentUserId: 'u-hr-self'));
      },
      verify: (bloc) {
        verifyNever(() => repo.resignEmployee(any(), reason: any(named: 'reason')));
        verifyNever(() => repo.deactivateInternalAccount(any()));
        expect(bloc.state.submitStatus, SubmitStatus.failure);
        expect(bloc.state.actionFailure, isA<ForbiddenFailure>());
      },
    );

    blocTest<HrDirectoryBloc, HrDirectoryState>(
      'đồng bộ tài khoản nội bộ ↔ hồ sơ phát thông báo thành công và tải lại',
      setUp: () {
        when(() => repo.syncStaffAccounts()).thenAnswer(
          (_) async => const Result.success(
            StaffAccountSyncResult(createdCount: 1, existingCount: 4, message: 'Đã liên kết 1 tài khoản'),
          ),
        );
      },
      build: () => HrDirectoryBloc(repo),
      act: (bloc) => bloc.add(const HrAccountsSyncRequested()),
      verify: (bloc) {
        verify(() => repo.syncStaffAccounts()).called(1);
        expect(bloc.state.actionMessage, 'Đã liên kết 1 tài khoản');
      },
    );
  });
}
