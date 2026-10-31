import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/entities/staff_leave_request.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/entities/staff_payroll.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/repositories/staff_hr_repository.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/usecases/create_staff_leave_request_usecase.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/usecases/get_my_payroll_usecase.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/usecases/get_my_staff_leave_requests_usecase.dart';
import 'package:hoa_nang_mobile/features/staff_hr/presentation/bloc/staff_hr_bloc.dart';
import 'package:hoa_nang_mobile/features/staff_hr/presentation/bloc/staff_hr_event.dart';
import 'package:hoa_nang_mobile/features/staff_hr/presentation/bloc/staff_hr_state.dart';

class _FakeStaffHrRepository implements StaffHrRepository {
  @override
  Future<MyStaffLeaveOverview> getMyLeaveRequests() async {
    return const MyStaffLeaveOverview(
      employee: StaffEmployeeSummary(
        id: 'emp-1',
        employeeCode: 'NV-2026-001',
        fullName: 'Cô Nguyễn Thị Lan',
        position: 'teacher',
      ),
      requests: [
        StaffLeaveRequestItem(
          id: 'lr-1',
          leaveType: 'annual',
          startDate: '2026-10-20',
          endDate: '2026-10-21',
          totalDays: 2,
          reason: 'Giải quyết việc gia đình tại quê',
          status: 'approved',
        ),
      ],
    );
  }

  @override
  Future<StaffLeaveRequestItem> createLeaveRequest({
    required String employeeId,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    return StaffLeaveRequestItem(
      id: 'lr-2',
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      totalDays: 1,
      reason: reason,
      status: 'pending',
    );
  }

  @override
  Future<StaffPayrollSlip?> getMyPayroll({
    required int month,
    required int year,
  }) async {
    return StaffPayrollSlip(
      id: 'pay-1',
      month: month,
      year: year,
      baseSalary: 9500000,
      standardWorkDays: 26,
      actualWorkDays: 26,
      totalAllowances: 1200000,
      totalDeductions: 950000,
      overtimePay: 300000,
      grossSalary: 11000000,
      netSalary: 10050000,
      status: 'confirmed',
    );
  }
}

void main() {
  late _FakeStaffHrRepository repository;

  setUp(() {
    repository = _FakeStaffHrRepository();
  });

  StaffHrBloc buildBloc() => StaffHrBloc(
    getMyLeaveRequestsUseCase: GetMyStaffLeaveRequestsUseCase(repository),
    createLeaveRequestUseCase: CreateStaffLeaveRequestUseCase(repository),
    getMyPayrollUseCase: GetMyPayrollUseCase(repository),
  );

  group('StaffHrBloc (P3-02)', () {
    blocTest<StaffHrBloc, StaffHrState>(
      'tải hồ sơ nhân sự, đơn xin nghỉ phép và phiếu lương cá nhân thành công',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const StaffHrOverviewRequested(month: 10, year: 2026)),
      expect: () => [
        isA<StaffHrState>()
            .having((s) => s.status, 'status', StaffHrStatus.loading)
            .having((s) => s.requestGeneration, 'requestGeneration', 1),
        isA<StaffHrState>()
            .having((s) => s.status, 'status', StaffHrStatus.success)
            .having(
              (s) => s.employee?.employeeCode,
              'employeeCode',
              'NV-2026-001',
            )
            .having((s) => s.leaveRequests.length, 'leaveRequests.length', 1)
            .having((s) => s.payroll?.netSalary, 'netSalary', 10050000),
      ],
    );

    blocTest<StaffHrBloc, StaffHrState>(
      'gửi đơn xin nghỉ phép nhân sự hợp lệ thành công',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const StaffLeaveRequestSubmitted(
          employeeId: 'emp-1',
          reason: 'Khám sức khỏe định kỳ theo lịch hẹn bệnh viện',
        ),
      ),
      expect: () => [
        isA<StaffHrState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          isTrue,
        ),
        isA<StaffHrState>()
            .having((s) => s.isSubmitting, 'isSubmitting', isFalse)
            .having((s) => s.leaveRequests.length, 'leaveRequests.length', 1)
            .having(
              (s) => s.actionMessage,
              'actionMessage',
              contains('Đã gửi đơn xin nghỉ phép'),
            ),
      ],
    );
  });
}
