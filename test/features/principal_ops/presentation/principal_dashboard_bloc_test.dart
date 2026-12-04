import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

ExecutiveSummary _sampleSummary({String mode = 'principal'}) => ExecutiveSummary(
  workspaceMode: mode,
  selectedMonth: '2026-12',
  today: '2026-12-03',
  actorName: mode == 'vice_principal' ? 'Cô Phó HT' : 'Cô Hiệu trưởng',
  actorPositionLabel: mode == 'vice_principal' ? 'Phó Hiệu trưởng' : 'Hiệu trưởng',
  campus: 'Cơ sở chính',
  students: const StudentAttendanceOverview(
    totalEnrolled: 100,
    totalClassrooms: 5,
    totalCapacity: 125,
    occupancyRate: 80,
    attendedToday: 92,
    presentToday: 90,
    lateToday: 2,
    excusedAbsentToday: 5,
    unexcusedAbsentToday: 3,
    notCheckedInToday: 0,
    pickedUpToday: 10,
    atSchoolWaitingPickup: 82,
    todayAttendanceRate: 92,
    classesCompletedAttendance: 5,
    classesWithDailyCare: 4,
  ),
  hr: const HrPayrollOverview(
    totalStaff: 20,
    activeStaffCount: 20,
    checkedInStaffToday: 19,
    lateStaffToday: 1,
    shortageClassCount: 0,
    missingTeacherTotal: 0,
    pendingLeaveCount: 1,
  ),
  boarding: const BoardingOverview(
    activeMenuName: 'Tuần 49',
    hasApprovedMenuToday: true,
    plannedMealsToday: 92,
    cookedMealsToday: 92,
    deliveredMealsToday: 92,
    receivedMealsToday: 92,
    mealDiscrepanciesCount: 0,
    storedSamplesCount: 4,
    heldInspectionsCount: 0,
    isSample24hComplete: true,
    allergyStudentCount: 2,
    nearExpiryCount: 0,
  ),
);

void main() {
  late _MockPrincipalOpsRepo repo;

  setUp(() {
    repo = _MockPrincipalOpsRepo();
  });

  group('PrincipalDashboardBloc', () {
    blocTest<PrincipalDashboardBloc, PrincipalDashboardState>(
      'loads executive summary, work, alerts, and active emergency in parallel (tolerating partial failure)',
      build: () {
        when(
          () => repo.getExecutiveSummary(
            month: any(named: 'month'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(_sampleSummary()));
        when(
          () => repo.getPrincipalWork(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(PrincipalWorkCounts(payroll: 2, leave: 1)));
        when(
          () => repo.getPrincipalAlerts(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(PrincipalAlerts(date: '2026-12-03', missingTeacherTotal: 1)));
        when(
          () => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
        return PrincipalDashboardBloc(repo);
      },
      act: (bloc) => bloc.add(const PrincipalDashboardLoaded(month: '2026-12')),
      expect: () => [
        isA<PrincipalDashboardState>().having((s) => s.status, 'status', LoadStatus.loading),
        isA<PrincipalDashboardState>()
            .having((s) => s.status, 'status', LoadStatus.success)
            .having((s) => s.summary?.actorName, 'actorName', 'Cô Hiệu trưởng')
            .having((s) => s.workCounts?.payroll, 'payroll', 2)
            .having((s) => s.alerts?.missingTeacherTotal, 'missing', 1)
            .having((s) => s.activeEmergency, 'emergency', isNull)
            .having((s) => s.summaryFailure, 'summaryFailure', isNull)
            .having((s) => s.alertsFailure, 'alertsFailure', isNull)
            .having((s) => s.emergencyFailure, 'emergencyFailure', isA<ForbiddenFailure>()),
      ],
    );

    blocTest<PrincipalDashboardBloc, PrincipalDashboardState>(
      'preserves alertsFailure and summaryFailure honestly on partial failure and clears them on successful refresh',
      build: () {
        var call = 0;
        when(
          () => repo.getExecutiveSummary(
            month: any(named: 'month'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          call++;
          if (call == 1) {
            return const Result.failure(NetworkFailure(message: 'Mất kết nối KPI'));
          }
          return Result.success(_sampleSummary());
        });
        when(
          () => repo.getPrincipalWork(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(PrincipalWorkCounts(leave: 2)));
        when(() => repo.getPrincipalAlerts(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          if (call == 1) {
            return const Result.failure(ServerFailure(message: 'Lỗi tải cảnh báo'));
          }
          return const Result.success(PrincipalAlerts(date: '2026-12-03'));
        });
        when(
          () => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(null));
        return PrincipalDashboardBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const PrincipalDashboardLoaded(month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PrincipalDashboardRefreshed());
      },
      expect: () => [
        isA<PrincipalDashboardState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalDashboardState>()
            .having((s) => s.status, 'partial success', LoadStatus.success)
            .having((s) => s.summary, 'summary null', isNull)
            .having((s) => s.alerts, 'alerts null', isNull)
            .having((s) => s.summaryFailure, 'summaryFailure set', isA<NetworkFailure>())
            .having((s) => s.alertsFailure, 'alertsFailure set', isA<ServerFailure>()),
        isA<PrincipalDashboardState>().having((s) => s.status, 'refreshing', LoadStatus.refreshing),
        isA<PrincipalDashboardState>()
            .having((s) => s.status, 'recovered', LoadStatus.success)
            .having((s) => s.summary, 'summary loaded', isNotNull)
            .having((s) => s.alerts, 'alerts loaded', isNotNull)
            .having((s) => s.summaryFailure, 'summaryFailure cleared', isNull)
            .having((s) => s.alertsFailure, 'alertsFailure cleared', isNull),
      ],
    );

    blocTest<PrincipalDashboardBloc, PrincipalDashboardState>(
      'resolves active emergency mode and reloads dashboard',
      build: () {
        when(
          () => repo.resolveEmergencyMode(id: 'em1', resolutionNote: 'An toàn'),
        ).thenAnswer((_) async => const Result.success('Đã kết thúc chế độ khẩn cấp'));
        when(
          () => repo.getExecutiveSummary(
            month: any(named: 'month'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(_sampleSummary()));
        when(
          () => repo.getPrincipalWork(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(PrincipalWorkCounts()));
        when(
          () => repo.getPrincipalAlerts(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(PrincipalAlerts(date: '2026-12-03')));
        when(
          () => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(null));
        return PrincipalDashboardBloc(repo);
      },
      act: (bloc) => bloc.add(const EmergencyModeResolved(id: 'em1', resolutionNote: 'An toàn')),
      expect: () => [
        isA<PrincipalDashboardState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalDashboardState>()
            .having((s) => s.submitStatus, 'success', SubmitStatus.success)
            .having((s) => s.feedbackMessage, 'msg', 'Đã kết thúc chế độ khẩn cấp')
            .having((s) => s.activeEmergency, 'cleared', isNull),
        isA<PrincipalDashboardState>().having((s) => s.status, 'reloaded', LoadStatus.success),
      ],
    );

    blocTest<PrincipalDashboardBloc, PrincipalDashboardState>(
      'sends internal directive and surfaces server feedback',
      build: () {
        when(
          () => repo.sendInternalAnnouncement(
            category: 'directive',
            priority: 'urgent',
            title: 'Họp khẩn',
            message: 'Tập trung lúc 16h',
            roles: const ['teacher'],
          ),
        ).thenAnswer((_) async => const Result.success('Đã gửi thông báo tới 12 nhân viên'));
        return PrincipalDashboardBloc(repo);
      },
      act: (bloc) => bloc.add(
        const InternalDirectiveSent(
          category: 'directive',
          priority: 'urgent',
          title: 'Họp khẩn',
          message: 'Tập trung lúc 16h',
          roles: ['teacher'],
        ),
      ),
      expect: () => [
        isA<PrincipalDashboardState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalDashboardState>()
            .having((s) => s.submitStatus, 'success', SubmitStatus.success)
            .having((s) => s.feedbackMessage, 'msg', 'Đã gửi thông báo tới 12 nhân viên'),
      ],
    );
  });
}
