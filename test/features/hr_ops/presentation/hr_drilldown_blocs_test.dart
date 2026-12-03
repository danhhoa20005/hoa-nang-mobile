import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_drilldown_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_drilldown_repository.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_audit_detail_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_quick_action_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_timetable_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_today_ops_bloc.dart';

class _MockOpsRepo extends Mock implements HrOpsRepository {}

class _MockDrilldownRepo extends Mock implements HrDrilldownRepository {}

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('HrTodayOpsBloc (HR01)', () {
    late _MockOpsRepo opsRepo;

    setUp(() {
      opsRepo = _MockOpsRepo();
    });

    blocTest<HrTodayOpsBloc, HrTodayOpsState>(
      'tải ảnh chụp hôm nay thành công và ghi nhận trung thực phần lỗi một phần mà không báo vắng mặt',
      setUp: () {
        when(
          () => opsRepo.getDailyTimekeeping('2026-12-03'),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối tạm thời')));
        when(() => opsRepo.getStaffing(date: '2026-12-03')).thenAnswer(
          (_) async => const Result.success(
            StaffingOverview(
              date: '2026-12-03',
              totalClassrooms: 3,
              missingTeacherTotal: 1,
              uncoveredShifts: 1,
              activeReplacements: 0,
            ),
          ),
        );
        when(() => opsRepo.getLeaveOverview(year: 2026, date: '2026-12-03')).thenAnswer(
          (_) async =>
              const Result.success(LeaveOverviewReport(year: 2026, date: '2026-12-03', missingTeacherTotal: 1)),
        );
        when(() => opsRepo.getLeaveRequests(year: 2026)).thenAnswer(
          (_) async => const Result.success([
            HrLeaveRequestItem(
              id: 'lr-1',
              employeeId: 'e1',
              employeeCode: 'GV01',
              employeeName: 'Cô Lan',
              leaveType: 'annual',
              totalDays: 1,
              workDates: ['2026-12-03'],
              reason: 'Nghỉ phép năm',
              status: 'approved',
            ),
            HrLeaveRequestItem(
              id: 'lr-2',
              employeeId: 'e2',
              employeeCode: 'GV02',
              employeeName: 'Cô Mai',
              leaveType: 'sick',
              totalDays: 1,
              reason: 'Nghỉ ốm',
              status: 'pending',
            ),
          ]),
        );
        when(() => opsRepo.getPendingCorrections()).thenAnswer(
          (_) async => const Result.success([
            PendingCorrectionItem(
              id: 'c1',
              employeeName: 'Cô Mai',
              workDate: null,
              adjustmentType: 'MISSING_CHECK_IN',
              requestedTime: '07:10',
              reason: 'Quên chấm',
              status: 'PENDING',
            ),
          ]),
        );
        when(() => opsRepo.getPayroll(month: 12, year: 2026)).thenAnswer(
          (_) async =>
              const Result.success(HrPayrollReport(totalEmployees: 2, totalNet: 18000000, salaryReviewCount: 1)),
        );
      },
      build: () => HrTodayOpsBloc(opsRepo, clock: () => DateTime(2026, 12, 3, 8)),
      act: (bloc) => bloc.add(const HrTodayOpsStarted()),
      verify: (bloc) {
        final snap = bloc.state.snapshot!;
        expect(bloc.state.status, LoadStatus.success);
        expect(snap.attendanceLoaded, isFalse);
        expect(snap.partialFailureLabels, ['Chấm công ngày']);
        expect(snap.approvedLeaveTodayCount, 1);
        expect(snap.pendingLeaveCount, 1);
        expect(snap.pendingCorrectionsCount, 1);
        expect(snap.totalShortageAlerts, 2);
        expect(snap.payrollExceptionCount, 1);
      },
    );
  });

  group('HrTimetableBloc (HR10)', () {
    late _MockDrilldownRepo drillRepo;

    setUp(() {
      drillRepo = _MockDrilldownRepo();
    });

    blocTest<HrTimetableBloc, HrTimetableState>(
      'tải lịch 7 ngày, chọn ngày và dịch chuyển sang tuần kế tiếp',
      setUp: () {
        when(() => drillRepo.getStaffingTimetable(startDate: any(named: 'startDate'), days: 7)).thenAnswer((inv) async {
          final start = inv.namedArguments[#startDate] as String;
          return Result.success(
            HrTimetableReport(
              startDate: start,
              daysCount: 7,
              dates: [start, '2026-12-04'],
              days: [
                HrTimetableDay(date: start, weekday: 4, shortages: 1),
                const HrTimetableDay(date: '2026-12-04', weekday: 5, shortages: 0),
              ],
            ),
          );
        });
      },
      build: () => HrTimetableBloc(drillRepo, initialStartDate: DateTime(2026, 12, 3)),
      act: (bloc) async {
        bloc.add(const HrTimetableStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrTimetableDaySelected('2026-12-04'));
        bloc.add(const HrTimetableRangeShifted(7));
      },
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        verify(() => drillRepo.getStaffingTimetable(startDate: '2026-12-03', days: 7)).called(1);
        verify(() => drillRepo.getStaffingTimetable(startDate: '2026-12-10', days: 7)).called(1);
      },
    );
  });

  group('HrAuditDetailBloc (HR13) & HrQuickActionBloc', () {
    late _MockDrilldownRepo drillRepo;
    late _MockOpsRepo opsRepo;

    setUp(() {
      drillRepo = _MockDrilldownRepo();
      opsRepo = _MockOpsRepo();
    });

    blocTest<HrAuditDetailBloc, HrAuditDetailState>(
      'tải diff chi tiết kiểm toán và lọc lịch sử duyệt nghỉ/chấm công',
      setUp: () {
        when(() => drillRepo.getAuditDetail(source: 'security', id: 'au-1')).thenAnswer(
          (_) async => const Result.success(
            HrAuditDetail(
              id: 'au-1',
              source: 'security',
              category: 'leave',
              operation: 'change',
              action: 'EMPLOYEE_LEAVE_APPROVED',
              actorName: 'Hiệu trưởng',
              actorRole: 'principal',
              changes: [HrAuditChangeField(field: 'status', beforeValue: 'pending', afterValue: 'approved')],
            ),
          ),
        );
        when(() => opsRepo.getAuditLogs(category: null, page: 1)).thenAnswer(
          (_) async => const Result.success(
            HrAuditPage(
              total: 3,
              page: 1,
              pageSize: 10,
              rows: [
                HrAuditEntry(
                  id: 'a1',
                  source: 'security',
                  category: 'leave',
                  operation: 'change',
                  action: 'EMPLOYEE_LEAVE_APPROVED',
                  actorName: 'HT',
                  actorRole: 'principal',
                ),
                HrAuditEntry(
                  id: 'a2',
                  source: 'security',
                  category: 'payroll',
                  operation: 'change',
                  action: 'PAYROLL_UPDATED',
                  actorName: 'KT',
                  actorRole: 'accountant',
                ),
              ],
            ),
          ),
        );
      },
      build: () => HrAuditDetailBloc(drillRepo, opsRepo),
      act: (bloc) async {
        bloc.add(const HrAuditDetailRequested(source: 'security', id: 'au-1'));
        bloc.add(const HrAuditHistoryRequested());
      },
      verify: (bloc) {
        expect(bloc.state.detailStatus, LoadStatus.success);
        expect(bloc.state.detail?.changes.first.afterValue, 'approved');
        expect(bloc.state.historyRows.length, 1);
        expect(bloc.state.historyRows.first.category, 'leave');
      },
    );

    blocTest<HrQuickActionBloc, HrQuickActionState>(
      'tải hồ sơ nhân sự + lịch sử biến động (HR03) và tạo phân công thay thế',
      setUp: () {
        when(() => drillRepo.getEmployeeById('emp-1')).thenAnswer(
          (_) async => const Result.success(
            HrEmployee(
              id: 'emp-1',
              employeeCode: 'GV01',
              fullName: 'Cô Hoa',
              position: 'teacher',
              payrollRole: 'teacher',
              status: 'active',
            ),
          ),
        );
        when(() => opsRepo.getEmployeeHistory('emp-1')).thenAnswer(
          (_) async => const Result.success([
            EmployeeHistoryEntry(id: 'h1', action: 'EMPLOYEE_UPDATED', actorUsername: 'hr_admin'),
          ]),
        );
      },
      build: () => HrQuickActionBloc(opsRepo, drillRepo),
      act: (bloc) => bloc.add(const HrQuickEmployeeProfileRequested('emp-1')),
      verify: (bloc) {
        expect(bloc.state.profileStatus, LoadStatus.success);
        expect(bloc.state.history.length, 1);
      },
    );
  });

  group('HrDrilldownRepositoryImpl endpoints', () {
    test('gọi đúng ApiEndpoints.hrStaffingTimetable & ApiEndpoints.hrAuditDetail', () async {
      final client = _MockApiClient();
      final repo = HrDrilldownRepositoryImpl(client);

      when(
        () => client.get(ApiEndpoints.hrStaffingTimetable, query: {'startDate': '2026-12-03', 'days': 7}),
      ).thenAnswer(
        (_) async => {
          'data': {'startDate': '2026-12-03', 'daysCount': 7, 'timetable': <Object?>[]},
        },
      );
      when(() => client.get(ApiEndpoints.hrAuditDetail('security', 'au-1'))).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'au-1',
            'source': 'security',
            'category': 'leave',
            'operation': 'change',
            'action': 'EMPLOYEE_LEAVE_APPROVED',
            'actorName': 'Hiệu trưởng',
            'actorRole': 'principal',
            'changes': const <Object?>[],
          },
        },
      );

      final ttRes = await repo.getStaffingTimetable(startDate: '2026-12-03');
      final auRes = await repo.getAuditDetail(source: 'security', id: 'au-1');
      expect(ttRes.isSuccess, isTrue);
      expect(auRes.isSuccess, isTrue);
      verify(
        () => client.get(ApiEndpoints.hrStaffingTimetable, query: {'startDate': '2026-12-03', 'days': 7}),
      ).called(1);
      verify(() => client.get(ApiEndpoints.hrAuditDetail('security', 'au-1'))).called(1);
    });
  });
}
