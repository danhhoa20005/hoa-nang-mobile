import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_approval_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_ops_repository_impl.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_approvals_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_operations_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_finance_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/internal_directive_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockApiClient extends Mock implements ApiClient {}

class _MockApprovalsBloc extends MockBloc<PrincipalApprovalsEvent, PrincipalApprovalsState>
    implements PrincipalApprovalsBloc {}

class _MockOperationsBloc extends MockBloc<PrincipalOperationsEvent, PrincipalOperationsState>
    implements PrincipalOperationsBloc {}

class _MockDashboardBloc extends MockBloc<PrincipalDashboardEvent, PrincipalDashboardState>
    implements PrincipalDashboardBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

const _novPayroll = PayrollApprovalItem(
  id: 'pay-nov',
  employeeCode: 'GV001',
  employeeName: 'Cô Mai',
  departmentName: 'Chuyên môn',
  payrollRole: 'teacher',
  month: 11,
  year: 2026,
  grossSalary: 12000000,
  netSalary: 11200000,
  status: 'reviewed',
  employeeUserId: 'u-t1',
);

const _decPayroll = PayrollApprovalItem(
  id: 'pay-dec',
  employeeCode: 'GV002',
  employeeName: 'Cô Lan',
  departmentName: 'Chuyên môn',
  payrollRole: 'teacher',
  month: 12,
  year: 2026,
  grossSalary: 13000000,
  netSalary: 12000000,
  status: 'reviewed',
  employeeUserId: 'u-t2',
);

const _sampleClassroom = PrincipalClassroom(
  id: 'cls-1',
  name: 'Mầm 1',
  fullName: 'Lớp Mầm 1',
  ageGroup: '3-4',
  campus: 'CS1',
  maxSize: 25,
  currentStudents: 20,
  schoolYear: '2026-2027',
  status: 'active',
);

const _sampleGuardDashboard = GuardLiveDashboard(
  date: '2026-12-04',
  enrolled: 100,
  arrived: 95,
  departed: 10,
  remaining: 85,
  pickupPending: 2,
  pickupCompleted: 10,
  visitorsInside: 1,
  openIncidents: 0,
);

ExecutiveSummary _summaryForMonth(String month) => ExecutiveSummary(
  workspaceMode: 'principal',
  selectedMonth: month,
  today: '2026-12-04',
  actorName: 'Cô Hiệu trưởng',
  actorPositionLabel: 'Hiệu trưởng',
  campus: 'CS1',
  students: const StudentAttendanceOverview(
    totalEnrolled: 100,
    totalClassrooms: 5,
    totalCapacity: 125,
    occupancyRate: 80,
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
  hr: const HrPayrollOverview(
    totalStaff: 20,
    activeStaffCount: 20,
    checkedInStaffToday: 20,
    lateStaffToday: 0,
    shortageClassCount: 0,
    missingTeacherTotal: 0,
    pendingLeaveCount: 0,
  ),
  boarding: const BoardingOverview(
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

void main() {
  late _MockPrincipalOpsRepo repo;

  setUpAll(() {
    registerFallbackValue(const ApprovalsRefreshed());
    registerFallbackValue(const OperationsRefreshed());
    registerFallbackValue(
      const InternalDirectiveSent(category: 'directive', priority: 'high', title: '', message: '', roles: []),
    );
  });

  setUp(() {
    repo = _MockPrincipalOpsRepo();
  });

  group('F-23 P0-3 Fail-closed AccountingPeriodInfo.status', () {
    test('missing status defaults to unknown (fail-closed), never open', () {
      final info = PrincipalApprovalMapper.accountingPeriodFromJson({'month': '2026-12'});
      expect(info.status, 'unknown');
      expect(info.isOpen, isFalse);
      expect(info.isClosed, isFalse);
      expect(info.isUnknown, isTrue);
    });

    testWidgets('ApprovalFinanceSection renders unknown period fail-closed without close/reopen button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: ApprovalFinanceSection(
                month: '2026-12',
                currentUserId: 'p1',
                currentEmployeeCode: 'HT01',
                busy: false,
                payrolls: const [],
                operatingExpenses: const [],
                refunds: const [],
                periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'unknown'),
                onMonthChanged: (_) {},
                onTogglePeriod: (_) {},
                onConfirmPayroll: (_) {},
                onReopenPayroll: (_) {},
                onReviewExpense: (_, _) {},
                onReviewRefund: (_, _) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không xác định'), findsOneWidget);
      expect(find.text('Đang mở'), findsNothing);
      expect(find.text('Chốt & khóa kỳ tháng'), findsNothing);
      expect(find.text('Mở lại kỳ kế toán'), findsNothing);
    });
  });

  group('F-23 P0-5 PrincipalApprovalsBloc races, partialFailure, stale month clearing, and mutation guards', () {
    test('month change clears prior month payrolls and periodInfo and surfaces partialFailure', () async {
      when(
        () => repo.getPayrolls(month: 11, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([_novPayroll]));
      when(
        () => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải lương T12')));
      when(
        () => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-11', status: 'open')));
      when(
        () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi tải kỳ T12')));

      final bloc = PrincipalApprovalsBloc(repo);
      bloc.add(const ApprovalsStarted(isVicePrincipal: false, month: '2026-11'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.payrolls, [_novPayroll]);
      expect(bloc.state.accountingPeriod?.month, '2026-11');
      expect(bloc.state.partialFailure, isNull);

      bloc.add(const ApprovalsMonthChanged('2026-12'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.month, '2026-12');
      expect(bloc.state.payrolls, isEmpty);
      expect(bloc.state.accountingPeriod, isNull);
      expect(bloc.state.partialFailure, isA<NetworkFailure>());
      await bloc.close();
    });

    test(
      'cross-bucket race: late ApprovalsStarted(2026-11) is cancelled and does not overwrite ApprovalsMonthChanged(2026-12)',
      () async {
        final novPayrollsC = Completer<Result<List<PayrollApprovalItem>>>();
        Cancellation? novToken;
        when(() => repo.getPayrolls(month: 11, year: 2026, cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          novToken = inv.namedArguments[#cancellation] as Cancellation?;
          return novPayrollsC.future;
        });
        when(
          () => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_decPayroll]));
        when(
          () => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-11', status: 'closed')));
        when(
          () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));

        final bloc = PrincipalApprovalsBloc(repo);
        bloc.add(const ApprovalsStarted(isVicePrincipal: false, month: '2026-11'));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const ApprovalsMonthChanged('2026-12'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(novToken?.isCancelled, isTrue);
        expect(bloc.state.payrolls, [_decPayroll]);
        expect(bloc.state.accountingPeriod?.month, '2026-12');

        novPayrollsC.complete(const Result.success([_novPayroll]));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.month, '2026-12');
        expect(bloc.state.payrolls, [_decPayroll]);
        expect(bloc.state.accountingPeriod?.month, '2026-12');
        await bloc.close();
      },
    );

    test('blocks concurrent cross-bucket mutations while submitStatus is submitting', () async {
      final confirmC = Completer<Result<String>>();
      when(() => repo.confirmPayroll('pay-1')).thenAnswer((_) => confirmC.future);
      when(
        () => repo.closeAccountingPeriod(
          month: any(named: 'month'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async => const Result.success('Đã khóa kỳ'));
      when(
        () => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));

      final bloc = PrincipalApprovalsBloc(repo);
      bloc.add(const ApprovalsStarted(isVicePrincipal: false, month: '2026-12'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc
        ..add(const PayrollConfirmed('pay-1'))
        ..add(const AccountingPeriodToggled(close: true, reason: 'Chốt sổ cuối tháng hợp lệ'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verify(() => repo.confirmPayroll('pay-1')).called(1);
      verifyNever(
        () => repo.closeAccountingPeriod(
          month: any(named: 'month'),
          reason: any(named: 'reason'),
        ),
      );

      confirmC.complete(const Result.success('Đã xác nhận'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await bloc.close();
    });

    testWidgets('PrincipalApprovalsView renders partialFailure inline banner with Retry', (tester) async {
      final approvalsBloc = _MockApprovalsBloc();
      when(() => approvalsBloc.state).thenReturn(
        const PrincipalApprovalsState(
          status: LoadStatus.success,
          month: '2026-12',
          partialFailure: ServerFailure(message: 'Lỗi tải một phần hàng đợi'),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<PrincipalApprovalsBloc>.value(
            value: approvalsBloc,
            child: const PrincipalApprovalsView(isVicePrincipal: false, currentUserId: 'p1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppNoticeBanner), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      verify(() => approvalsBloc.add(const ApprovalsRefreshed())).called(1);
    });
  });

  group('F-23 P0-5 PrincipalOperationsBloc, PrincipalReportsBloc, PrincipalDashboardBloc guards', () {
    test(
      'PrincipalOperationsBloc surfaces partialFailure, cancels cross-segment race, and blocks concurrent mutations',
      () async {
        final classCompleter = Completer<Result<List<PrincipalClassroom>>>();
        Cancellation? classesToken;
        when(() => repo.getClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          classesToken = inv.namedArguments[#cancellation] as Cancellation?;
          return classCompleter.future;
        });
        when(
          () => repo.getStudents(
            classroomId: any(named: 'classroomId'),
            search: any(named: 'search'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getTeacherCandidates(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getGuardDashboard(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_sampleGuardDashboard));
        when(
          () => repo.getSecurityIncidents(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải sự cố')));
        when(
          () => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(null));

        final bloc = PrincipalOperationsBloc(repo);
        bloc.add(const OperationsStarted());
        await Future<void>.delayed(Duration.zero);

        bloc.add(const OperationsSegmentChanged(PrincipalOpsSegment.security));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(classesToken?.isCancelled, isTrue);
        expect(bloc.state.segment, PrincipalOpsSegment.security);
        expect(bloc.state.guardDashboard, _sampleGuardDashboard);
        expect(bloc.state.partialFailure, isA<NetworkFailure>());

        // Late classes response must not overwrite state
        classCompleter.complete(const Result.success([_sampleClassroom]));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.classrooms, isEmpty);
        expect(bloc.state.segment, PrincipalOpsSegment.security);

        // Concurrent cross-bucket mutations blocked
        final createC = Completer<Result<String>>();
        when(
          () => repo.createClassroom(
            name: any(named: 'name'),
            ageGroup: any(named: 'ageGroup'),
            maxSize: any(named: 'maxSize'),
            schoolYear: any(named: 'schoolYear'),
            fullName: any(named: 'fullName'),
            campus: any(named: 'campus'),
          ),
        ).thenAnswer((_) => createC.future);
        when(() => repo.acknowledgeIncident(any())).thenAnswer((_) async => const Result.success('Đã tiếp nhận'));

        bloc
          ..add(const ClassroomCreated(name: 'Mầm 2', ageGroup: '3-4', maxSize: 25, schoolYear: '2026-2027'))
          ..add(const SecurityIncidentAcknowledged('inc-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        verifyNever(() => repo.acknowledgeIncident(any()));
        createC.complete(const Result.success('Đã tạo lớp'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await bloc.close();
      },
    );

    testWidgets('PrincipalOperationsView renders partialFailure inline banner with Retry', (tester) async {
      final opsBloc = _MockOperationsBloc();
      when(() => opsBloc.state).thenReturn(
        const PrincipalOperationsState(
          status: LoadStatus.success,
          partialFailure: NetworkFailure(message: 'Mất kết nối một phần dữ liệu vận hành'),
        ),
      );

      await tester.pumpWidget(
        _wrap(BlocProvider<PrincipalOperationsBloc>.value(value: opsBloc, child: const PrincipalOperationsView())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppNoticeBanner), findsOneWidget);
      final retryFinder = find.text('Thử lại');
      expect(retryFinder, findsOneWidget);
      await tester.ensureVisible(retryFinder);
      await tester.pumpAndSettle();
      await tester.tap(retryFinder);
      verify(() => opsBloc.add(const OperationsRefreshed())).called(1);
    });

    test(
      'PrincipalReportsBloc clears prior month reports on ReportsMonthChanged and cancels cross-month race',
      () async {
        const novAcc = AccountingSummaryReport(
          month: '2026-11',
          period: '11-2026',
          invoiceCount: 10,
          billed: 10000000,
          paidToDate: 9000000,
          remaining: 1000000,
          overdue: 0,
          payrollCount: 5,
          payrollTotalNet: 5000000,
          tuitionIncome: 9000000,
          payrollOutflow: 5000000,
          operatingOutflow: 0,
          purchaseOutflow: 0,
          refundOutflow: 0,
          recordedNet: 4000000,
        );
        const decAcc = AccountingSummaryReport(
          month: '2026-12',
          period: '12-2026',
          invoiceCount: 12,
          billed: 12000000,
          paidToDate: 11000000,
          remaining: 1000000,
          overdue: 0,
          payrollCount: 5,
          payrollTotalNet: 5000000,
          tuitionIncome: 11000000,
          payrollOutflow: 5000000,
          operatingOutflow: 0,
          purchaseOutflow: 0,
          refundOutflow: 0,
          recordedNet: 6000000,
        );
        const novFin = FinancePeriodReport(
          period: '11-2026',
          totalInvoices: 10,
          totalAmount: 10000000,
          totalPaid: 9000000,
          totalRemaining: 1000000,
          paidCount: 9,
          partialCount: 1,
          unpaidCount: 0,
        );

        when(
          () => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(novAcc));
        when(
          () => repo.getFinanceReport('11-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(novFin));
        when(
          () => repo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(decAcc));
        when(
          () => repo.getFinanceReport('12-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi tải báo cáo T12')));

        final bloc = PrincipalReportsBloc(repo);
        bloc.add(const ReportsStarted(isVicePrincipal: false, month: '2026-11'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.financeReport?.period, '11-2026');

        bloc.add(const ReportsMonthChanged('2026-12'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.month, '2026-12');
        expect(bloc.state.accountingSummary?.month, '2026-12');
        expect(bloc.state.financeReport, isNull);
        expect(bloc.state.partialFailure, isA<ServerFailure>());
        await bloc.close();
      },
    );

    test('PrincipalDashboardBloc cancels cross-bucket load race and blocks concurrent mutations', () async {
      final novSummaryC = Completer<Result<ExecutiveSummary>>();
      Cancellation? novToken;
      when(
        () => repo.getExecutiveSummary(
          month: '2026-11',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        novToken = inv.namedArguments[#cancellation] as Cancellation?;
        return novSummaryC.future;
      });
      when(
        () => repo.getExecutiveSummary(
          month: '2026-12',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(_summaryForMonth('2026-12')));
      when(
        () => repo.getPrincipalWork(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PrincipalWorkCounts()));
      when(
        () => repo.getPrincipalAlerts(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PrincipalAlerts(date: '2026-12-04')));
      when(
        () => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));

      final bloc = PrincipalDashboardBloc(repo);
      bloc.add(const PrincipalDashboardLoaded(month: '2026-11'));
      await Future<void>.delayed(Duration.zero);

      bloc.add(const PrincipalDashboardLoaded(month: '2026-12'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(novToken?.isCancelled, isTrue);
      expect(bloc.state.summary?.selectedMonth, '2026-12');

      novSummaryC.complete(Result.success(_summaryForMonth('2026-11')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.summary?.selectedMonth, '2026-12');

      final resolveC = Completer<Result<String>>();
      when(() => repo.resolveEmergencyMode(id: 'em-1', resolutionNote: 'An toàn')).thenAnswer((_) => resolveC.future);
      when(
        () => repo.sendInternalAnnouncement(
          category: any(named: 'category'),
          priority: any(named: 'priority'),
          title: any(named: 'title'),
          message: any(named: 'message'),
          roles: any(named: 'roles'),
          location: any(named: 'location'),
          eventAt: any(named: 'eventAt'),
          requestId: any(named: 'requestId'),
        ),
      ).thenAnswer((_) async => const Result.success('Đã gửi'));

      bloc
        ..add(const EmergencyModeResolved(id: 'em-1', resolutionNote: 'An toàn'))
        ..add(
          const InternalDirectiveSent(
            category: 'directive',
            priority: 'high',
            title: 'Thông báo',
            message: 'Nội dung',
            roles: ['teacher'],
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verifyNever(
        () => repo.sendInternalAnnouncement(
          category: any(named: 'category'),
          priority: any(named: 'priority'),
          title: any(named: 'title'),
          message: any(named: 'message'),
          roles: any(named: 'roles'),
          location: any(named: 'location'),
          eventAt: any(named: 'eventAt'),
          requestId: any(named: 'requestId'),
        ),
      );

      resolveC.complete(const Result.failure(NetworkFailure(message: 'Lỗi mạng')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitStatus, SubmitStatus.failure);
      await bloc.close();
    });

    test('PrincipalOpsRepositoryImpl forwards pinned requestId in sendInternalAnnouncement body', () async {
      final client = _MockApiClient();
      const pinnedId = 'req-pinned-12345678';
      when(
        () => client.post(ApiEndpoints.hrInternalAnnouncements, body: any(named: 'body')),
      ).thenAnswer((_) async => {'success': true, 'message': 'OK'});

      final impl = PrincipalOpsRepositoryImpl(client);
      await impl.sendInternalAnnouncement(
        category: 'directive',
        priority: 'high',
        title: 'Chỉ đạo',
        message: 'Kiểm tra an toàn',
        roles: const ['teacher'],
        requestId: pinnedId,
      );

      verify(
        () => client.post(
          ApiEndpoints.hrInternalAnnouncements,
          body: {
            'category': 'directive',
            'priority': 'high',
            'title': 'Chỉ đạo',
            'message': 'Kiểm tra an toàn',
            'roles': ['teacher'],
            'requestId': pinnedId,
          },
        ),
      ).called(1);
    });

    testWidgets('showInternalDirectiveSheet pins a non-empty requestId on InternalDirectiveSent', (tester) async {
      final dashBloc = _MockDashboardBloc();
      when(() => dashBloc.state).thenReturn(const PrincipalDashboardState(status: LoadStatus.success));
      final sentIds = <String?>[];
      when(() => dashBloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is InternalDirectiveSent) sentIds.add(ev.requestId);
      });

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showInternalDirectiveSheet(ctx, bloc: dashBloc, pinnedRequestId: 'pinned-dir-001'),
                child: const Text('OPEN'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Họp chuyên môn');
      await tester.enterText(find.byType(TextField).at(1), 'Tập trung lúc 15h');
      await tester.ensureVisible(find.text('Tiếp tục & Xác nhận gửi'));
      await tester.tap(find.text('Tiếp tục & Xác nhận gửi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xác nhận gửi'));
      await tester.pumpAndSettle();

      expect(sentIds, ['pinned-dir-001']);
    });
  });
}
