import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_module_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_drilldown_repository.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_decision_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_directives_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_incident_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_menu_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_module_drilldown_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approval_labels.dart';

class _MockOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockDrilldownRepo extends Mock implements PrincipalDrilldownRepository {}

ExecutiveSummary _summary() => const ExecutiveSummary(
  workspaceMode: 'principal',
  selectedMonth: '2026-12',
  today: '2026-12-03',
  actorName: 'Cô Hiệu trưởng',
  actorPositionLabel: 'Hiệu trưởng',
  campus: 'Cơ sở chính',
  students: StudentAttendanceOverview(
    totalEnrolled: 100,
    totalClassrooms: 5,
    totalCapacity: 120,
    occupancyRate: 83,
    attendedToday: 95,
    presentToday: 94,
    lateToday: 1,
    excusedAbsentToday: 3,
    unexcusedAbsentToday: 2,
    notCheckedInToday: 0,
    pickedUpToday: 5,
    atSchoolWaitingPickup: 90,
    todayAttendanceRate: 95,
    classesCompletedAttendance: 5,
    classesWithDailyCare: 5,
  ),
  hr: HrPayrollOverview(
    totalStaff: 20,
    activeStaffCount: 20,
    checkedInStaffToday: 20,
    lateStaffToday: 0,
    shortageClassCount: 0,
    missingTeacherTotal: 0,
    pendingLeaveCount: 0,
  ),
  boarding: BoardingOverview(
    activeMenuName: 'Tuần 49',
    hasApprovedMenuToday: true,
    plannedMealsToday: 95,
    cookedMealsToday: 95,
    deliveredMealsToday: 95,
    receivedMealsToday: 95,
    mealDiscrepanciesCount: 0,
    storedSamplesCount: 4,
    heldInspectionsCount: 0,
    isSample24hComplete: true,
    allergyStudentCount: 1,
    nearExpiryCount: 0,
  ),
);

const _sampleIncident = SecurityIncidentItem(
  id: 'inc-1',
  incidentDate: '2026-12-03',
  category: 'unauthorized_person',
  severity: 'serious',
  location: 'Cổng chính',
  description: 'Người lạ hỏi đón trẻ',
  status: 'open',
  reportedByName: 'Bảo vệ Sơn',
);

/// Chạy kiểm tra đóng BLoC giữa lúc future đang chờ và khẳng định không phát sinh `StateError`.
Future<void> _expectZeroZoneErrors(Future<void> Function() body) async {
  final errors = <Object>[];
  await runZonedGuarded(() async {
    await body();
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }, (error, _) => errors.add(error));
  expect(errors, isEmpty);
}

void main() {
  late _MockOpsRepo opsRepo;
  late _MockDrilldownRepo drilldownRepo;

  setUp(() {
    opsRepo = _MockOpsRepo();
    drilldownRepo = _MockDrilldownRepo();
  });

  group('PrincipalOps mid-flight close safety (100X-01)', () {
    test('PrincipalModuleDrilldownBloc: đóng BLoC khi future chưa xong không ném StateError', () async {
      final summaryCompleter = Completer<Result<ExecutiveSummary>>();
      final savedCompleter = Completer<Result<List<SavedReportSummary>>>();
      when(() => opsRepo.getExecutiveSummary(month: any(named: 'month'))).thenAnswer((_) => summaryCompleter.future);
      when(
        () => drilldownRepo.getSavedReports(reportType: any(named: 'reportType')),
      ).thenAnswer((_) => savedCompleter.future);

      await _expectZeroZoneErrors(() async {
        final bloc = PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo);
        bloc.add(const AttendanceOverviewLoaded(month: '2026-12'));
        bloc.add(const SavedReportsLoaded());
        await Future<void>.delayed(Duration.zero);
        await bloc.close();

        summaryCompleter.complete(Result.success(_summary()));
        savedCompleter.complete(const Result.success([]));
      });
    });

    test('PrincipalMenuDetailBloc: đóng sheet khi getMenuDetail đang chạy không ném StateError', () async {
      final completer = Completer<Result<WeeklyMenuDetail>>();
      when(() => drilldownRepo.getMenuDetail('m-1')).thenAnswer((_) => completer.future);

      await _expectZeroZoneErrors(() async {
        final bloc = PrincipalMenuDetailBloc(drilldownRepo);
        bloc.add(const MenuDetailLoaded('m-1'));
        await Future<void>.delayed(Duration.zero);
        await bloc.close();

        completer.complete(
          const Result.success(
            WeeklyMenuDetail(
              id: 'm-1',
              className: 'Mầm 1',
              schoolYear: '2026-2027',
              weekNumber: 49,
              status: 'pending_approval',
              dietaryType: 'standard',
              createdByName: 'Bếp trưởng',
            ),
          ),
        );
      });
    });

    test('PrincipalDecisionHistoryBloc & PrincipalDirectivesHistoryBloc: đóng giữa chừng an toàn', () async {
      final decisionsCompleter = Completer<Result<List<PrincipalDecisionRecord>>>();
      final directivesCompleter = Completer<Result<List<SentInternalDirective>>>();
      when(() => drilldownRepo.getPrincipalDecisions(limit: 50)).thenAnswer((_) => decisionsCompleter.future);
      when(() => drilldownRepo.getInternalAnnouncements(page: 1)).thenAnswer((_) => directivesCompleter.future);

      await _expectZeroZoneErrors(() async {
        final decBloc = PrincipalDecisionHistoryBloc(drilldownRepo)..add(const DecisionHistoryLoaded());
        final dirBloc = PrincipalDirectivesHistoryBloc(drilldownRepo)..add(const SentDirectivesLoaded());
        await Future<void>.delayed(Duration.zero);
        await decBloc.close();
        await dirBloc.close();

        decisionsCompleter.complete(const Result.success([]));
        directivesCompleter.complete(const Result.success([]));
      });
    });

    test('PrincipalDashboardBloc: đóng giữa Future.wait không ném StateError', () async {
      final summaryCompleter = Completer<Result<ExecutiveSummary>>();
      when(
        () => opsRepo.getExecutiveSummary(
          month: any(named: 'month'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => summaryCompleter.future);
      when(
        () => opsRepo.getPrincipalWork(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PrincipalWorkCounts()));
      when(
        () => opsRepo.getPrincipalAlerts(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PrincipalAlerts(date: '2026-12-03')));
      when(
        () => opsRepo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));

      await _expectZeroZoneErrors(() async {
        final bloc = PrincipalDashboardBloc(opsRepo)..add(const PrincipalDashboardLoaded(month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        await bloc.close();

        summaryCompleter.complete(Result.success(_summary()));
      });
    });

    test('PrincipalApprovalsBloc: đóng giữa khi tải tài chính không ném StateError', () async {
      final payrollCompleter = Completer<Result<List<PayrollApprovalItem>>>();
      when(
        () => opsRepo.getPayrolls(
          month: any(named: 'month'),
          year: any(named: 'year'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => payrollCompleter.future);
      when(
        () => opsRepo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.getRefundRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));

      await _expectZeroZoneErrors(() async {
        final bloc = PrincipalApprovalsBloc(opsRepo)
          ..add(const ApprovalsStarted(isVicePrincipal: false, month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        await bloc.close();

        payrollCompleter.complete(const Result.success([]));
      });
    });

    test('PrincipalOperationsBloc & PrincipalReportsBloc: đóng giữa restartable fetch an toàn', () async {
      final classCompleter = Completer<Result<List<PrincipalClassroom>>>();
      final accCompleter = Completer<Result<AccountingSummaryReport>>();
      when(
        () => opsRepo.getClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => classCompleter.future);
      when(
        () => opsRepo.getStudents(
          classroomId: any(named: 'classroomId'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.getTeacherCandidates(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => accCompleter.future);
      when(() => opsRepo.getFinanceReport(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          FinancePeriodReport(
            period: '12-2026',
            totalInvoices: 10,
            totalAmount: 1000000,
            totalPaid: 800000,
            totalRemaining: 200000,
            paidCount: 8,
            partialCount: 1,
            unpaidCount: 1,
          ),
        ),
      );

      await _expectZeroZoneErrors(() async {
        final opsBloc = PrincipalOperationsBloc(opsRepo)..add(const OperationsStarted());
        final repBloc = PrincipalReportsBloc(opsRepo)
          ..add(const ReportsStarted(isVicePrincipal: false, month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        await opsBloc.close();
        await repBloc.close();

        classCompleter.complete(const Result.success([]));
        accCompleter.complete(
          const Result.success(
            AccountingSummaryReport(
              month: '2026-12',
              period: '12-2026',
              invoiceCount: 10,
              billed: 1000000,
              paidToDate: 800000,
              remaining: 200000,
              overdue: 0,
              payrollCount: 5,
              payrollTotalNet: 500000,
              tuitionIncome: 800000,
              payrollOutflow: 500000,
              operatingOutflow: 100000,
              purchaseOutflow: 50000,
              refundOutflow: 0,
              recordedNet: 150000,
            ),
          ),
        );
      });
    });

    test('PrincipalIncidentDetailBloc: đóng khi ghi chỉ đạo đang chờ không ném StateError', () async {
      final completer = Completer<Result<SecurityIncidentItem>>();
      when(
        () => drilldownRepo.addIncidentInstruction(id: 'inc-1', note: 'Xử lý ngay'),
      ).thenAnswer((_) => completer.future);

      await _expectZeroZoneErrors(() async {
        final bloc = PrincipalIncidentDetailBloc(
          initialIncident: _sampleIncident,
          opsRepository: opsRepo,
          drilldownRepository: drilldownRepo,
        )..add(const IncidentInstructionAdded('Xử lý ngay'));
        await Future<void>.delayed(Duration.zero);
        final closing = bloc.close();
        completer.complete(const Result.success(_sampleIncident));
        await closing;
      });
    });
  });

  group('PrincipalApprovalLabels localization (UX-03)', () {
    test('Việt hóa vai trò, phân loại và nguồn nhật ký kiểm toán HR', () {
      expect(PrincipalApprovalLabels.roleLabel('vice_principal'), 'Phó Hiệu trưởng');
      expect(PrincipalApprovalLabels.roleLabel('kitchen'), 'Bếp / Dinh dưỡng');
      expect(PrincipalApprovalLabels.auditCategory('payroll'), 'Bảng lương');
      expect(PrincipalApprovalLabels.auditCategory('timekeeping'), 'Chấm công');
      expect(PrincipalApprovalLabels.auditSource('mobile'), 'Ứng dụng di động');
      expect(PrincipalApprovalLabels.auditSource(''), 'Hệ thống');
    });
  });
}
