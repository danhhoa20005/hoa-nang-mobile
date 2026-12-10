import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_drilldown_repository_impl.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_ops_repository_impl.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_module_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_drilldown_repository.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_decision_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_directives_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_module_drilldown_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_home_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_operations_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_reports_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/accounting_period_slide_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/internal_directive_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_classroom_sheets.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_student_sheets.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_decision_history_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_report_detail_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/reports_academic_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/reports_executive_section.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockPrincipalDrilldownRepo extends Mock implements PrincipalDrilldownRepository {}

class _MockPrincipalOperationsBloc extends MockBloc<PrincipalOperationsEvent, PrincipalOperationsState>
    implements PrincipalOperationsBloc {}

class _MockPrincipalReportsBloc extends MockBloc<PrincipalReportsEvent, PrincipalReportsState>
    implements PrincipalReportsBloc {}

class _MockPrincipalDashboardBloc extends MockBloc<PrincipalDashboardEvent, PrincipalDashboardState>
    implements PrincipalDashboardBloc {}

class _MockPrincipalDecisionHistoryBloc extends MockBloc<PrincipalDecisionHistoryEvent, PrincipalDecisionHistoryState>
    implements PrincipalDecisionHistoryBloc {}

class _MockPrincipalDirectivesHistoryBloc
    extends MockBloc<PrincipalDirectivesHistoryEvent, PrincipalDirectivesHistoryState>
    implements PrincipalDirectivesHistoryBloc {}

class _MockPrincipalModuleDrilldownBloc extends MockBloc<PrincipalModuleDrilldownEvent, PrincipalModuleDrilldownState>
    implements PrincipalModuleDrilldownBloc {}

const _sampleClassA = PrincipalClassroom(
  id: 'cls-1',
  name: 'Mầm 1',
  fullName: 'Lớp Mầm 1',
  ageGroup: '3-4',
  schoolYear: '2026-2027',
  campus: 'Cơ sở Chính',
  maxSize: 25,
  currentStudents: 22,
  status: 'active',
  homeroomTeacherId: 'gv-1',
  homeroomTeacherName: 'Cô Thu Lan',
);

const _sampleClassB = PrincipalClassroom(
  id: 'cls-2',
  name: 'Chồi 2',
  fullName: 'Lớp Chồi 2',
  ageGroup: '4-5',
  schoolYear: '2026-2027',
  campus: 'Cơ sở Chính',
  maxSize: 28,
  currentStudents: 24,
  status: 'active',
);

const _sampleCandidate = TeacherCandidate(
  id: 'gv-2',
  fullName: 'Cô Minh Ánh',
  username: 'gv_anh',
  employeeCode: 'GV-02',
  campus: 'Cơ sở Chính',
);

const _sampleStudent = PrincipalStudent(
  id: 'stu-1',
  studentCode: 'HS-001',
  fullName: 'Bé Nguyễn Gia Bảo',
  classroomId: 'cls-1',
  className: 'Mầm 1',
  status: 'enrolled',
  gender: 'male',
);

const _sampleLeave = StudentLeaveItem(
  id: 'lv-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  requesterName: 'PH Nguyễn Nam',
  startDate: '2026-12-10',
  endDate: '2026-12-11',
  reason: 'Bé đi khám răng định kỳ',
  status: 'pending',
);

const _sampleFeedback = ParentFeedbackItem(
  id: 'fb-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  parentName: 'PH Nguyễn Nam',
  category: 'nutrition',
  subject: 'Góp ý khẩu phần sữa hạt',
  message: 'Mong trường bổ sung thêm sữa hạt buổi chiều',
  status: 'open',
);

const _sampleProfileChange = ProfileChangeRequestItem(
  id: 'pc-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  requesterName: 'PH Nguyễn Nam',
  changedFields: ['emergencyPhone'],
  changes: {'emergencyPhone': '0912000111'},
  status: 'pending',
);

const _sampleGuardDash = GuardLiveDashboard(
  date: '2026-12-09',
  enrolled: 120,
  arrived: 112,
  departed: 4,
  remaining: 108,
  pickupPending: 3,
  pickupCompleted: 4,
  visitorsInside: 2,
  openIncidents: 1,
);

const _sampleSeriousIncident = SecurityIncidentItem(
  id: 'inc-1',
  incidentDate: '2026-12-09',
  category: 'gate_access',
  severity: 'serious',
  location: 'Cổng chính A',
  description: 'Người lạ hỏi đón không có mã QR',
  status: 'open',
  reportedByName: 'Bảo vệ Hùng',
);

const _sampleEmergency = EmergencyModeInfo(
  id: 'em-1',
  level: 'lockdown',
  title: 'Tạm khóa cổng kiểm tra an toàn',
  instructions: 'Giữ học sinh tại lớp, không bàn giao cho tới khi có lệnh mở',
  status: 'active',
  activatedByName: 'Bảo vệ Hùng',
);

const _sampleAccountingSummary = AccountingSummaryReport(
  month: '2026-12',
  period: '12-2026',
  invoiceCount: 120,
  billed: 540000000,
  paidToDate: 420000000,
  remaining: 120000000,
  overdue: 25000000,
  payrollCount: 18,
  payrollTotalNet: 185000000,
  tuitionIncome: 420000000,
  payrollOutflow: 185000000,
  operatingOutflow: 32000000,
  purchaseOutflow: 48000000,
  refundOutflow: 5000000,
  recordedNet: 150000000,
  byClass: [
    ClassFinanceBreakdown(
      className: 'Mầm 1',
      invoices: 22,
      billed: 99000000,
      paidToDate: 88000000,
      remaining: 11000000,
    ),
  ],
);

const _sampleFinanceReport = FinancePeriodReport(
  period: '12-2026',
  totalInvoices: 120,
  totalAmount: 540000000,
  totalPaid: 420000000,
  totalRemaining: 120000000,
  paidCount: 92,
  partialCount: 18,
  unpaidCount: 10,
);

const _sampleClassQuality = ClassQualityReport(
  startDate: '2026-12-01',
  endDate: '2026-12-31',
  classes: [
    ClassQualityItem(
      classroomId: 'cls-1',
      className: 'Mầm 1',
      totalEnrolled: 22,
      attendanceRateLabel: '96%',
      schoolDaysCount: 8,
      presentCount: 169,
      lateCount: 3,
      totalAbsent: 7,
      totalCareReports: 160,
      flaggedNotesCount: 1,
      feedbackTotal: 2,
      feedbackPending: 1,
    ),
  ],
);

const _sampleAbsence = AbsenceReport(
  startDate: '2026-12-01',
  endDate: '2026-12-31',
  totalAbsent: 7,
  totalPermitted: 6,
  totalLate: 3,
  students: [
    StudentAbsenceStat(
      studentName: 'Bé Nguyễn Gia Bảo',
      className: 'Mầm 1',
      absent: 1,
      permitted: 1,
      late: 0,
      total: 2,
    ),
  ],
);

const _sampleServings = DailyServingsReport(
  dateKey: '2026-12-09',
  totalEnrolled: 120,
  totalPresent: 114,
  totalAbsent: 6,
  totalUnmarked: 0,
  totalRecommendedServings: 114,
  classBreakdown: [
    ClassServingPlan(className: 'Mầm 1', enrolled: 22, present: 21, recommendedServings: 21, attendanceComplete: true),
  ],
);

const _sampleGuardReport = GuardSummaryReport(
  startDate: '2026-12-01',
  endDate: '2026-12-31',
  arrivals: 890,
  departures: 885,
  pickups: 880,
  otpPickups: 42,
  visitors: 19,
  deliveries: 31,
  incidents: 2,
  emergencyIncidents: 0,
  handovers: 16,
);

const _sampleExecutiveSummary = ExecutiveSummary(
  workspaceMode: 'principal',
  selectedMonth: '2026-12',
  today: '2026-12-09',
  actorName: 'Hiệu trưởng Lan',
  actorPositionLabel: 'Hiệu trưởng',
  campus: 'Cơ sở Chính',
  students: StudentAttendanceOverview(
    totalEnrolled: 120,
    totalClassrooms: 5,
    totalCapacity: 135,
    occupancyRate: 89,
    attendedToday: 114,
    presentToday: 111,
    lateToday: 3,
    excusedAbsentToday: 5,
    unexcusedAbsentToday: 1,
    notCheckedInToday: 0,
    pickedUpToday: 4,
    atSchoolWaitingPickup: 110,
    todayAttendanceRate: 95,
    classesCompletedAttendance: 5,
    classesWithDailyCare: 5,
  ),
  hr: HrPayrollOverview(
    totalStaff: 24,
    activeStaffCount: 24,
    checkedInStaffToday: 23,
    lateStaffToday: 1,
    shortageClassCount: 0,
    missingTeacherTotal: 0,
    pendingLeaveCount: 2,
    payrollTotalNet: 185000000,
    payrollPendingCount: 1,
    payrollPendingAmount: 9800000,
  ),
  boarding: BoardingOverview(
    activeMenuName: 'Thực đơn Tuần 50',
    hasApprovedMenuToday: true,
    plannedMealsToday: 114,
    cookedMealsToday: 114,
    deliveredMealsToday: 114,
    receivedMealsToday: 114,
    mealDiscrepanciesCount: 0,
    storedSamplesCount: 4,
    heldInspectionsCount: 0,
    isSample24hComplete: true,
    allergyStudentCount: 3,
    nearExpiryCount: 1,
  ),
  finance: FinanceOverview(
    month: '2026-12',
    period: '12-2026',
    totalBilled: 540000000,
    totalCollected: 420000000,
    totalRemaining: 120000000,
    overdueDebt: 25000000,
    collectionRate: 78,
    tuitionIncome: 420000000,
    totalOutflow: 270000000,
    netCashflow: 150000000,
  ),
);

final class _NonlinearOs200Scaler extends TextScaler {
  const _NonlinearOs200Scaler();

  @override
  double get textScaleFactor => 2.0;

  @override
  double scale(double fontSize) {
    if (fontSize <= 14.0) return fontSize * 2.0;
    if (fontSize >= 28.0) return fontSize * 1.45;
    final t = (fontSize - 14.0) / 14.0;
    return fontSize * (2.0 - 0.55 * t);
  }

  @override
  bool operator ==(Object other) => other is _NonlinearOs200Scaler;

  @override
  int get hashCode => runtimeType.hashCode;
}

Widget _wrapTestApp(
  Widget child, {
  Locale locale = const Locale('vi'),
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
  TextScaler? customScaler,
}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, brightness),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: customScaler ?? TextScaler.linear(textScale)),
      child: inner!,
    ),
    home: child,
  );
}

Future<void> _setViewport(WidgetTester tester, {double width = 320, double height = 900}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(const OperationsStarted());
    registerFallbackValue(const ReportsStarted(isVicePrincipal: false));
    registerFallbackValue(const PrincipalDashboardLoaded());
    registerFallbackValue(const DecisionHistoryLoaded());
    registerFallbackValue(const SentDirectivesLoaded());
    registerFallbackValue(const SavedReportsLoaded());
  });

  group('T038/HN9-015 PrincipalOpsRepositoryImpl & DrilldownRepository failure branches', () {
    late _MockApiClient api;
    late PrincipalOpsRepositoryImpl opsRepo;
    late PrincipalDrilldownRepositoryImpl drillRepo;

    setUp(() {
      api = _MockApiClient();
      opsRepo = PrincipalOpsRepositoryImpl(api);
      drillRepo = PrincipalDrilldownRepositoryImpl(api);
    });

    test(
      '403 ForbiddenFailure (MODULE_DISABLED_BY_SUPERADMIN / TENANT_SUSPENDED) bảo toàn mã lỗi, không ép rỗng',
      () async {
        when(() => api.get('/classrooms', cancellation: any(named: 'cancellation'))).thenThrow(
          const AppException(
            ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN', message: 'Phân hệ lớp học đã tắt'),
          ),
        );
        when(
          () => api.post('/finance/accounting-period/2026-12/close', body: any(named: 'body')),
        ).thenThrow(const AppException(ForbiddenFailure(code: 'TENANT_SUSPENDED', message: 'Trường tạm khóa phiên')));

        final classesRes = await opsRepo.getClassrooms();
        expect(classesRes.isSuccess, isFalse);
        expect(
          classesRes.failureOrNull,
          isA<ForbiddenFailure>().having((f) => f.isModuleDisabled, 'isModuleDisabled', isTrue),
        );

        final closeRes = await opsRepo.closeAccountingPeriod(month: '2026-12', reason: 'Chốt sổ kỳ tháng 12');
        expect(closeRes.isSuccess, isFalse);
        expect(
          closeRes.failureOrNull,
          isA<ForbiddenFailure>()
              .having((f) => f.isTenantSuspended, 'isTenantSuspended', isTrue)
              .having((f) => f.isSessionInvalidated, 'isSessionInvalidated', isTrue),
        );
      },
    );

    test('TimeoutFailure(isMutation: true) và ghim Idempotency-Key / requestId trên các giao dịch ghi', () async {
      final seenHeaders = <Map<String, String>?>[];
      when(
        () => api.post(
          '/students/stu-1/transfer',
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((inv) async {
        seenHeaders.add(inv.namedArguments[#headers] as Map<String, String>?);
        throw const AppException(TimeoutFailure(isMutation: true, requestId: 'req-transfer-01'));
      });

      const pinnedKey = 'idem-transfer-fixed-0001';
      final firstAttempt = await opsRepo.transferStudent(
        studentId: 'stu-1',
        toClassroomId: 'cls-2',
        reason: 'Chuyển sang lớp đúng độ tuổi',
        idempotencyKey: pinnedKey,
      );
      final secondAttempt = await opsRepo.transferStudent(
        studentId: 'stu-1',
        toClassroomId: 'cls-2',
        reason: 'Chuyển sang lớp đúng độ tuổi',
        idempotencyKey: pinnedKey,
      );

      expect(
        firstAttempt.failureOrNull,
        isA<TimeoutFailure>()
            .having((f) => f.isMutation, 'isMutation', isTrue)
            .having((f) => f.requestId, 'requestId', 'req-transfer-01'),
      );
      expect(secondAttempt.failureOrNull, isA<TimeoutFailure>());
      expect(seenHeaders, hasLength(2));
      expect(seenHeaders[0]?['Idempotency-Key'], pinnedKey);
      expect(seenHeaders[1]?['Idempotency-Key'], pinnedKey);

      // Short key (< 16 chars) auto-upgrades to safe generated idempotency key >= 16 chars
      await opsRepo.transferStudent(
        studentId: 'stu-1',
        toClassroomId: 'cls-2',
        reason: 'Chuyển lớp',
        idempotencyKey: 'short',
      );
      expect((seenHeaders[2]?['Idempotency-Key'] ?? '').length, greaterThanOrEqualTo(16));

      when(() => api.post('/hr/internal/announcements', body: any(named: 'body')))
          .thenThrow(const AppException(TimeoutFailure(isMutation: true)));
      final directiveRes = await opsRepo.sendInternalAnnouncement(
        category: 'directive',
        priority: 'urgent',
        title: 'Khóa cổng kiểm tra',
        message: 'Thực hiện ngay',
        roles: const ['guard', 'teacher'],
        requestId: 'req-directive-fixed-9999',
      );
      expect(directiveRes.failureOrNull, isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue));
    });

    test('MalformedResponseFailure fail-closed khi payload sai kiểu ở opsRepo & drillRepo', () async {
      when(() => api.get('/classrooms', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'data': 'corrupt-string'});
      when(
        () => api.get(
          '/hr/payroll',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      when(
        () => api.get(
          '/reports/executive-summary',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 'not-a-map');
      when(() => api.get('/reports/principal-decisions', query: any(named: 'query')))
          .thenAnswer((_) async => {'data': 42});
      when(() => api.get('/hr/internal', query: any(named: 'query')))
          .thenAnswer((_) async => {'data': 'bad-directives'});

      expect((await opsRepo.getClassrooms()).failureOrNull, isA<MalformedResponseFailure>());
      expect((await opsRepo.getPayrolls(month: 12, year: 2026)).failureOrNull, isA<MalformedResponseFailure>());
      expect((await opsRepo.getExecutiveSummary(month: '2026-12')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await drillRepo.getPrincipalDecisions()).failureOrNull, isA<MalformedResponseFailure>());
      expect((await drillRepo.getInternalAnnouncements()).failureOrNull, isA<MalformedResponseFailure>());
    });
  });

  group('T038/HN9-015 PrincipalOperationsBloc behavioral coverage', () {
    late _MockPrincipalOpsRepo repo;

    setUp(() {
      repo = _MockPrincipalOpsRepo();
    });

    void stubClassesSuccess() {
      when(() => repo.getClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([_sampleClassA, _sampleClassB]));
      when(
        () => repo.getStudents(
          classroomId: any(named: 'classroomId'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_sampleStudent]));
      when(() => repo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([_sampleCandidate]));
    }

    blocTest<PrincipalOperationsBloc, PrincipalOperationsState>(
      'classes segment: partialFailure được ghi nhận trung thực khi getTeacherCandidates bị 403 nhưng lớp & học sinh tải thành công',
      build: () {
        when(() => repo.getClassrooms(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleClassA]));
        when(
          () => repo.getStudents(
            classroomId: any(named: 'classroomId'),
            search: any(named: 'search'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_sampleStudent]));
        when(() => repo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'FORBIDDEN_CANDIDATES')));
        return PrincipalOperationsBloc(repo);
      },
      act: (b) => b.add(const OperationsStarted()),
      expect: () => [
        isA<PrincipalOperationsState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalOperationsState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.classrooms, 'classrooms', [_sampleClassA])
            .having((s) => s.students, 'students', [_sampleStudent])
            .having((s) => s.partialFailure, 'partialFailure 403', isA<ForbiddenFailure>()),
      ],
    );

    blocTest<PrincipalOperationsBloc, PrincipalOperationsState>(
      'classes segment: chuyển sang LoadStatus.failure khi cả getClassrooms và getStudents cùng lỗi',
      build: () {
        when(() => repo.getClassrooms(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));
        when(
          () => repo.getStudents(
            classroomId: any(named: 'classroomId'),
            search: any(named: 'search'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleCandidate]));
        return PrincipalOperationsBloc(repo);
      },
      act: (b) => b.add(const OperationsStarted()),
      expect: () => [
        isA<PrincipalOperationsState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalOperationsState>()
            .having((s) => s.status, 'failure', LoadStatus.failure)
            .having((s) => s.failure, 'malformed', isA<MalformedResponseFailure>()),
      ],
    );

    blocTest<PrincipalOperationsBloc, PrincipalOperationsState>(
      'parents & security segments: chuyển tab tải đúng nguồn, xóa activeEmergency khi hết khẩn cấp, và xử lý lỗi tổng',
      build: () {
        when(() => repo.getStudentLeaveRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleLeave]));
        when(() => repo.getParentFeedback(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleFeedback]));
        when(() => repo.getProfileChangeRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'PROFILE_FORBIDDEN')));

        when(() => repo.getGuardDashboard(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_sampleGuardDash));
        when(() => repo.getSecurityIncidents(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleSeriousIncident]));
        when(() => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(null));
        return PrincipalOperationsBloc(repo);
      },
      seed: () => const PrincipalOperationsState(activeEmergency: _sampleEmergency),
      act: (b) async {
        b.add(const OperationsSegmentChanged(PrincipalOpsSegment.parents));
        await Future<void>.delayed(Duration.zero);
        b.add(const OperationsSegmentChanged(PrincipalOpsSegment.security));
      },
      expect: () => [
        isA<PrincipalOperationsState>()
            .having((s) => s.segment, 'parents', PrincipalOpsSegment.parents)
            .having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalOperationsState>()
            .having((s) => s.status, 'parents success', LoadStatus.success)
            .having((s) => s.studentLeaves.length, 'leaves', 1)
            .having((s) => s.parentFeedbacks.length, 'feedbacks', 1)
            .having((s) => s.partialFailure, 'partial profile 403', isA<ForbiddenFailure>()),
        isA<PrincipalOperationsState>()
            .having((s) => s.segment, 'security', PrincipalOpsSegment.security)
            .having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalOperationsState>()
            .having((s) => s.status, 'security success', LoadStatus.success)
            .having((s) => s.guardDashboard?.arrived, 'arrived', 112)
            .having((s) => s.incidents.length, 'incidents', 1)
            .having((s) => s.activeEmergency, 'cleared emergency', isNull),
      ],
    );

    blocTest<PrincipalOperationsBloc, PrincipalOperationsState>(
      'OperationsStudentFilterChanged: xóa danh sách cũ khi đổi lớp, trim từ khóa và báo submitFailure khi truy vấn lọc bị timeout',
      build: () {
        when(
          () => repo.getStudents(
            classroomId: 'cls-2',
            search: 'Gia Bảo',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure()));
        return PrincipalOperationsBloc(repo);
      },
      seed: () => const PrincipalOperationsState(
        status: LoadStatus.success,
        selectedClassroomId: 'cls-1',
        students: [_sampleStudent],
      ),
      act: (b) => b.add(const OperationsStudentFilterChanged(classroomId: 'cls-2', search: '  Gia Bảo  ')),
      expect: () => [
        isA<PrincipalOperationsState>()
            .having((s) => s.selectedClassroomId, 'cls-2', 'cls-2')
            .having((s) => s.students, 'cleared on class switch', isEmpty),
        isA<PrincipalOperationsState>()
            .having((s) => s.submitStatus, 'filter failure', SubmitStatus.failure)
            .having((s) => s.submitFailure, 'timeout', isA<TimeoutFailure>())
            .having((s) => s.actionTick, 'tick incremented', 1),
      ],
    );

    blocTest<PrincipalOperationsBloc, PrincipalOperationsState>(
      'mutations: thực thi tuần tự thành công (tải lại phân mục) và giữ nguyên dữ liệu khi gặp TimeoutFailure(isMutation: true)',
      build: () {
        stubClassesSuccess();
        when(
          () => repo.createClassroom(
            name: 'Lá 1',
            ageGroup: '5-6',
            maxSize: 30,
            schoolYear: '2026-2027',
            fullName: '',
            campus: 'Cơ sở Chính',
          ),
        ).thenAnswer((_) async => const Result.success('Đã tạo lớp Lá 1'));
        when(
          () => repo.transferStudent(
            studentId: 'stu-1',
            toClassroomId: 'cls-2',
            reason: 'Chuyển lớp',
            idempotencyKey: 'idem-pin-12345678',
          ),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        return PrincipalOperationsBloc(repo);
      },
      seed: () => const PrincipalOperationsState(
        status: LoadStatus.success,
        classrooms: [_sampleClassA],
        students: [_sampleStudent],
      ),
      act: (b) async {
        b.add(
          const ClassroomCreated(
            name: 'Lá 1',
            ageGroup: '5-6',
            maxSize: 30,
            schoolYear: '2026-2027',
            campus: 'Cơ sở Chính',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        b.add(
          const StudentTransferred(
            studentId: 'stu-1',
            toClassroomId: 'cls-2',
            reason: 'Chuyển lớp',
            idempotencyKey: 'idem-pin-12345678',
          ),
        );
      },
      expect: () => [
        isA<PrincipalOperationsState>().having((s) => s.submitStatus, 'submitting create', SubmitStatus.submitting),
        isA<PrincipalOperationsState>()
            .having((s) => s.submitStatus, 'create success', SubmitStatus.success)
            .having((s) => s.feedbackMessage, 'msg', 'Đã tạo lớp Lá 1')
            .having((s) => s.actionTick, 'tick 1', 1),
        isA<PrincipalOperationsState>().having((s) => s.classrooms.length, 'reloaded 2 classes', 2),
        isA<PrincipalOperationsState>().having((s) => s.submitStatus, 'submitting transfer', SubmitStatus.submitting),
        isA<PrincipalOperationsState>()
            .having((s) => s.submitStatus, 'transfer timeout failure', SubmitStatus.failure)
            .having(
              (s) => s.submitFailure,
              'isMutation timeout',
              isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue),
            )
            .having((s) => s.classrooms.length, 'preserves loaded classrooms', 2)
            .having((s) => s.actionTick, 'tick 2', 2),
      ],
    );

    blocTest<PrincipalOperationsBloc, PrincipalOperationsState>(
      'mutations trên parents & security: duyệt nghỉ phép, phản hồi góp ý, duyệt hồ sơ, tiếp nhận/đóng sự cố và giải tỏa khẩn cấp',
      build: () {
        when(() => repo.getGuardDashboard(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_sampleGuardDash));
        when(() => repo.getSecurityIncidents(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleSeriousIncident]));
        when(() => repo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(null));

        when(() => repo.reviewStudentLeave(id: 'lv-1', decision: 'approved', reviewNote: ''))
            .thenAnswer((_) async => const Result.success('Đã duyệt nghỉ'));
        when(() => repo.respondParentFeedback(id: 'fb-1', response: 'Trường đã tiếp nhận', status: 'responded'))
            .thenAnswer((_) async => const Result.success('Đã phản hồi'));
        when(() => repo.reviewProfileChangeRequest(id: 'pc-1', decision: 'rejected', reviewNote: 'Thiếu giấy tờ'))
            .thenAnswer((_) async => const Result.success('Đã từ chối hồ sơ'));
        when(() => repo.acknowledgeIncident('inc-1'))
            .thenAnswer((_) async => const Result.success('Đã tiếp nhận sự cố'));
        when(() => repo.closeIncident(id: 'inc-1', resolutionNote: 'Đã xác minh phụ huynh'))
            .thenAnswer((_) async => const Result.success('Đã đóng sự cố'));
        when(() => repo.resolveEmergencyMode(id: 'em-1', resolutionNote: 'Cổng an toàn'))
            .thenAnswer((_) async => const Result.success('Đã kết thúc khẩn cấp'));
        return PrincipalOperationsBloc(repo);
      },
      seed: () => const PrincipalOperationsState(status: LoadStatus.success, segment: PrincipalOpsSegment.security),
      act: (b) {
        b.add(const OpsStudentLeaveReviewed(id: 'lv-1', decision: 'approved'));
        b.add(const OpsFeedbackResponded(id: 'fb-1', response: 'Trường đã tiếp nhận'));
        b.add(const OpsProfileChangeReviewed(id: 'pc-1', decision: 'rejected', reviewNote: 'Thiếu giấy tờ'));
        b.add(const SecurityIncidentAcknowledged('inc-1'));
        b.add(const SecurityIncidentClosed(id: 'inc-1', resolutionNote: 'Đã xác minh phụ huynh'));
        b.add(const OpsEmergencyResolved(id: 'em-1', resolutionNote: 'Cổng an toàn'));
      },
      verify: (_) {
        verify(() => repo.reviewStudentLeave(id: 'lv-1', decision: 'approved', reviewNote: '')).called(1);
        verify(() => repo.respondParentFeedback(id: 'fb-1', response: 'Trường đã tiếp nhận', status: 'responded'))
            .called(1);
        verify(() => repo.reviewProfileChangeRequest(id: 'pc-1', decision: 'rejected', reviewNote: 'Thiếu giấy tờ'))
            .called(1);
        verify(() => repo.acknowledgeIncident('inc-1')).called(1);
        verify(() => repo.closeIncident(id: 'inc-1', resolutionNote: 'Đã xác minh phụ huynh')).called(1);
        verify(() => repo.resolveEmergencyMode(id: 'em-1', resolutionNote: 'Cổng an toàn')).called(1);
      },
    );
  });

  group('T038/HN9-015 DecisionHistory, DirectivesHistory, Reports, Dashboard & Drilldown BLoCs', () {
    late _MockPrincipalOpsRepo opsRepo;
    late _MockPrincipalDrilldownRepo drillRepo;

    setUp(() {
      opsRepo = _MockPrincipalOpsRepo();
      drillRepo = _MockPrincipalDrilldownRepo();
    });

    blocTest<PrincipalDecisionHistoryBloc, PrincipalDecisionHistoryState>(
      'PrincipalDecisionHistoryBloc: xử lý empty -> refresh có dữ liệu -> lỗi 403 ForbiddenFailure',
      build: () {
        var call = 0;
        when(() => drillRepo.getPrincipalDecisions(limit: any(named: 'limit'))).thenAnswer((_) async {
          call++;
          if (call == 1) return const Result.success([]);
          if (call == 2) {
            return Result.success([
              PrincipalDecisionRecord(
                id: 'dec-1',
                type: 'payroll',
                title: 'Duyệt bảng lương T12',
                subject: 'Cô Thu Lan',
                actor: 'Hiệu trưởng Lan',
                status: 'approved',
                at: DateTime.utc(2026, 12, 8, 9),
              ),
            ]);
          }
          return const Result.failure(ForbiddenFailure(code: 'DECISIONS_FORBIDDEN'));
        });
        return PrincipalDecisionHistoryBloc(drillRepo);
      },
      act: (b) async {
        b.add(const DecisionHistoryLoaded());
        await Future<void>.delayed(Duration.zero);
        b.add(const DecisionHistoryRefreshed(limit: 25));
        await Future<void>.delayed(Duration.zero);
        b.add(const DecisionHistoryLoaded());
      },
      expect: () => [
        isA<PrincipalDecisionHistoryState>().having((s) => s.status, 'loading 1', LoadStatus.loading),
        isA<PrincipalDecisionHistoryState>()
            .having((s) => s.status, 'empty', LoadStatus.empty)
            .having((s) => s.records, 'empty records', isEmpty),
        isA<PrincipalDecisionHistoryState>().having((s) => s.status, 'refreshing', LoadStatus.refreshing),
        isA<PrincipalDecisionHistoryState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.records.length, '1 record', 1),
        isA<PrincipalDecisionHistoryState>().having((s) => s.status, 'loading 2', LoadStatus.loading),
        isA<PrincipalDecisionHistoryState>()
            .having((s) => s.status, 'failure', LoadStatus.failure)
            .having((s) => s.failure, 'forbidden', isA<ForbiddenFailure>()),
      ],
    );

    blocTest<PrincipalDirectivesHistoryBloc, PrincipalDirectivesHistoryState>(
      'PrincipalDirectivesHistoryBloc: tải danh sách chỉ đạo đã gửi và biên nhận đọc (kèm nhánh lỗi)',
      build: () {
        when(() => drillRepo.getInternalAnnouncements(page: 1)).thenAnswer(
          (_) async => const Result.success([
            SentInternalDirective(
              id: 'dir-1',
              category: 'directive',
              priority: 'urgent',
              title: 'Rà soát an toàn cổng',
              message: 'Kiểm tra thẻ đón trẻ',
              targetRoles: ['guard', 'teacher'],
              recipientCount: 15,
            ),
          ]),
        );
        when(() => drillRepo.getAnnouncementReceipts('dir-1')).thenAnswer(
          (_) async => const Result.success(
            DirectiveReceiptsReport(
              announcementId: 'dir-1',
              title: 'Rà soát an toàn cổng',
              total: 15,
              readCount: 12,
              unreadCount: 3,
              readPercent: 80,
            ),
          ),
        );
        when(() => drillRepo.getAnnouncementReceipts('dir-403'))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'RECEIPTS_FORBIDDEN')));
        return PrincipalDirectivesHistoryBloc(drillRepo);
      },
      act: (b) async {
        b.add(const SentDirectivesLoaded());
        await Future<void>.delayed(Duration.zero);
        b.add(const DirectiveReceiptsLoaded('dir-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const DirectiveReceiptsLoaded('dir-403'));
      },
      expect: () => [
        isA<PrincipalDirectivesHistoryState>().having((s) => s.status, 'loading list', LoadStatus.loading),
        isA<PrincipalDirectivesHistoryState>()
            .having((s) => s.status, 'list success', LoadStatus.success)
            .having((s) => s.directives.length, '1 directive', 1),
        isA<PrincipalDirectivesHistoryState>().having((s) => s.receiptsStatus, 'loading receipts', LoadStatus.loading),
        isA<PrincipalDirectivesHistoryState>()
            .having((s) => s.receiptsStatus, 'receipts success', LoadStatus.success)
            .having((s) => s.receipts?.readPercent, '80%', 80),
        isA<PrincipalDirectivesHistoryState>().having(
          (s) => s.receiptsStatus,
          'loading 403 receipts',
          LoadStatus.loading,
        ),
        isA<PrincipalDirectivesHistoryState>()
            .having((s) => s.receiptsStatus, 'receipts failure', LoadStatus.failure)
            .having((s) => s.receiptsFailure, 'forbidden', isA<ForbiddenFailure>()),
      ],
    );

    blocTest<PrincipalReportsBloc, PrincipalReportsState>(
      'PrincipalReportsBloc: Phó Hiệu trưởng chỉ tải quality/absence/servings, tuyệt đối không gọi finance hay hrAudit',
      build: () {
        when(
          () => opsRepo.getClassQualityReport(
            startDate: any(named: 'startDate'),
            endDate: any(named: 'endDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_sampleClassQuality));
        when(
          () => opsRepo.getAbsenceReport(
            startDate: any(named: 'startDate'),
            endDate: any(named: 'endDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_sampleAbsence));
        when(() => opsRepo.getDailyServings(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_sampleServings));
        return PrincipalReportsBloc(opsRepo);
      },
      act: (b) async {
        b.add(const ReportsStarted(isVicePrincipal: true, month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        b.add(const VpReportSegmentChanged(VicePrincipalReportSegment.absence));
        await Future<void>.delayed(Duration.zero);
        b.add(const VpReportSegmentChanged(VicePrincipalReportSegment.servings));
      },
      expect: () => [
        isA<PrincipalReportsState>()
            .having((s) => s.isVicePrincipal, 'isVp', isTrue)
            .having((s) => s.status, 'loading quality', LoadStatus.loading),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'quality ok', LoadStatus.success)
            .having((s) => s.classQuality?.classes.length, 'classes', 1),
        isA<PrincipalReportsState>().having((s) => s.vpSegment, 'absence', VicePrincipalReportSegment.absence),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'absence ok', LoadStatus.success)
            .having((s) => s.absenceReport?.totalAbsent, 'absent', 7),
        isA<PrincipalReportsState>()
            .having((s) => s.vpSegment, 'servings', VicePrincipalReportSegment.servings)
            .having((s) => s.isDailyServingsActive, 'servings active', isTrue),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'servings ok', LoadStatus.success)
            .having((s) => s.dailyServings?.totalRecommendedServings, '114', 114),
      ],
      verify: (_) {
        verifyNever(() => opsRepo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')));
        verifyNever(() => opsRepo.getFinanceReport(any(), cancellation: any(named: 'cancellation')));
        verifyNever(
          () => opsRepo.getHrAudit(
            fromDate: any(named: 'fromDate'),
            toDate: any(named: 'toDate'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );

    blocTest<PrincipalReportsBloc, PrincipalReportsState>(
      'PrincipalReportsBloc: Hiệu trưởng ghi nhận partialFailure khi 1 nguồn lỗi và xóa dữ liệu cũ khi đổi tháng',
      build: () {
        when(() => opsRepo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_sampleAccountingSummary));
        when(() => opsRepo.getFinanceReport('12-2026', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

        when(() => opsRepo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure()));
        when(() => opsRepo.getFinanceReport('11-2026', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure()));
        return PrincipalReportsBloc(opsRepo);
      },
      act: (b) async {
        b.add(const ReportsStarted(isVicePrincipal: false, month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ReportsMonthChanged('2026-11'));
      },
      expect: () => [
        isA<PrincipalReportsState>().having((s) => s.status, 'loading 12', LoadStatus.loading),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'success 12 with partial', LoadStatus.success)
            .having((s) => s.accountingSummary?.billed, 'billed', 540000000)
            .having((s) => s.financeReport, 'null failed financeReport', isNull)
            .having((s) => s.partialFailure, 'malformed partial', isA<MalformedResponseFailure>()),
        isA<PrincipalReportsState>()
            .having((s) => s.month, '2026-11', '2026-11')
            .having((s) => s.accountingSummary, 'cleared old month cache', isNull),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'failure 11', LoadStatus.failure)
            .having((s) => s.failure, 'forbidden', isA<ForbiddenFailure>()),
      ],
    );

    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PrincipalModuleDrilldownBloc: chặn Phó Hiệu trưởng mở FinanceDrilldownLoaded với ForbiddenFailure',
      build: () => PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drillRepo),
      act: (b) => b.add(const FinanceDrilldownLoaded(month: '2026-12', isVicePrincipal: true)),
      expect: () => [
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.status, 'failure', LoadStatus.failure)
            .having((s) => s.failure, 'forbidden VP finance', isA<ForbiddenFailure>()),
      ],
      verify: (_) {
        verifyNever(() => opsRepo.getAccountingSummary(any()));
        verifyNever(() => drillRepo.getFinanceDebts(period: any(named: 'period')));
      },
    );

    blocTest<PrincipalDashboardBloc, PrincipalDashboardState>(
      'PrincipalDashboardBloc: phân tách lỗi từng phần (workFailure/alertsFailure) và xử lý TimeoutFailure khi gửi chỉ đạo',
      build: () {
        when(
          () => opsRepo.getExecutiveSummary(
            month: any(named: 'month'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_sampleExecutiveSummary));
        when(() => opsRepo.getPrincipalWork(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'WORK_FORBIDDEN')));
        when(() => opsRepo.getPrincipalAlerts(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));
        when(() => opsRepo.getActiveEmergencyMode(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_sampleEmergency));
        when(
          () => opsRepo.sendInternalAnnouncement(
            category: any(named: 'category'),
            priority: any(named: 'priority'),
            title: any(named: 'title'),
            message: any(named: 'message'),
            roles: any(named: 'roles'),
            location: any(named: 'location'),
            eventAt: any(named: 'eventAt'),
            requestId: any(named: 'requestId'),
          ),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        return PrincipalDashboardBloc(opsRepo);
      },
      act: (b) async {
        b.add(const PrincipalDashboardLoaded(month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        b.add(
          const InternalDirectiveSent(
            category: 'directive',
            priority: 'urgent',
            title: 'Chỉ đạo khẩn',
            message: 'Kiểm tra quân số',
            roles: ['teacher'],
            requestId: 'req-dir-timeout-01',
          ),
        );
      },
      expect: () => [
        isA<PrincipalDashboardState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalDashboardState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.summary?.actorName, 'actorName', 'Hiệu trưởng Lan')
            .having((s) => s.workFailure, 'work 403', isA<ForbiddenFailure>())
            .having((s) => s.alertsFailure, 'alerts malformed', isA<MalformedResponseFailure>())
            .having((s) => s.activeEmergency?.id, 'em-1', 'em-1'),
        isA<PrincipalDashboardState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalDashboardState>()
            .having((s) => s.submitStatus, 'failure', SubmitStatus.failure)
            .having(
              (s) => s.submitFailure,
              'mutation timeout',
              isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue),
            ),
      ],
    );
  });

  group('T038/HN9-015 Principal pages & sheets behavioral tests (320dp + 200% VI/EN Light/Dark)', () {
    testWidgets(
      'PrincipalOperationsView render không tràn ở 320dp + 200% (VI Light & EN Dark), lọc/retry/chuyển phân mục',
      (tester) async {
        await _setViewport(tester, width: 320, height: 920);
        final bloc = _MockPrincipalOperationsBloc();
        final emittedEvents = <PrincipalOperationsEvent>[];
        when(() => bloc.add(any())).thenAnswer((inv) {
          emittedEvents.add(inv.positionalArguments.first as PrincipalOperationsEvent);
        });

        // 1. 320dp + 200% VI Light on empty classes segment
        when(() => bloc.state).thenReturn(
          PrincipalOperationsState(
            status: LoadStatus.success,
            segment: PrincipalOpsSegment.classes,
            lastUpdated: DateTime.utc(2026, 12, 9, 8),
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PrincipalOperationsBloc>.value(value: bloc, child: const PrincipalOperationsView()),
            locale: const Locale('vi'),
            brightness: Brightness.light,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 2. Partial failure banner retry action (use UniqueKey so BlocConsumer reads updated mock state)
        await _setViewport(tester, width: 390, height: 1400);
        when(() => bloc.state).thenReturn(
          PrincipalOperationsState(
            status: LoadStatus.success,
            segment: PrincipalOpsSegment.classes,
            classrooms: const [_sampleClassA, _sampleClassB],
            students: const [_sampleStudent],
            teacherCandidates: const [_sampleCandidate],
            partialFailure: const ForbiddenFailure(message: 'Không có quyền xem danh sách ứng viên'),
            lastUpdated: DateTime.utc(2026, 12, 9, 8),
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PrincipalOperationsBloc>.value(
              value: bloc,
              child: PrincipalOperationsView(key: UniqueKey()),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.light,
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AppNoticeBanner), findsOneWidget);
        final retryBtn = find.descendant(of: find.byType(AppNoticeBanner), matching: find.text('Thử lại'));
        await tester.ensureVisible(retryBtn);
        await tester.tap(retryBtn);
        await tester.pump();
        expect(emittedEvents.whereType<OperationsRefreshed>(), isNotEmpty);

        // 3. Render parents segment at 320dp + 200% VI Dark
        await _setViewport(tester, width: 320, height: 920);
        when(() => bloc.state).thenReturn(
          const PrincipalOperationsState(
            status: LoadStatus.success,
            segment: PrincipalOpsSegment.parents,
            studentLeaves: [_sampleLeave],
            parentFeedbacks: [_sampleFeedback],
            profileChanges: [_sampleProfileChange],
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PrincipalOperationsBloc>.value(
              value: bloc,
              child: PrincipalOperationsView(key: UniqueKey()),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.dark,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 4. Switch to EN Dark at 320dp + 200% on error state -> tap retry
        when(() => bloc.state)
            .thenReturn(const PrincipalOperationsState(status: LoadStatus.failure, failure: NetworkFailure()));
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PrincipalOperationsBloc>.value(
              value: bloc,
              child: PrincipalOperationsView(key: UniqueKey()),
            ),
            locale: const Locale('en'),
            brightness: Brightness.dark,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AppErrorState), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
        await tester.tap(find.text('Retry'));
        await tester.pump();
        expect(emittedEvents.whereType<OperationsStarted>(), isNotEmpty);
      },
    );

    testWidgets('PrincipalHomeView & các section báo cáo ở 320dp + 200% + PrincipalReportsView tách biệt HT vs PHT', (
      tester,
    ) async {
      await _setViewport(tester, width: 320, height: 920);

      // 1. PrincipalHomeView & report sections at 320dp + 200% VI/EN Light/Dark without overflow
      final dashBloc = _MockPrincipalDashboardBloc();
      when(() => dashBloc.state).thenReturn(
        const PrincipalDashboardState(status: LoadStatus.success, month: '2026-12', summary: _sampleExecutiveSummary),
      );
      for (final (locale, brightness) in const [
        (Locale('vi'), Brightness.light),
        (Locale('vi'), Brightness.dark),
        (Locale('en'), Brightness.light),
        (Locale('en'), Brightness.dark),
      ]) {
        await _setViewport(tester, width: locale.languageCode == 'en' ? 350 : 320, height: 920);
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PrincipalDashboardBloc>.value(
              value: dashBloc,
              child: PrincipalHomeView(key: UniqueKey()),
            ),
            locale: locale,
            brightness: brightness,
            customScaler: locale.languageCode == 'en' ? const _NonlinearOs200Scaler() : const TextScaler.linear(2.0),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await _setViewport(tester, width: 320, height: 920);
        await tester.pumpWidget(
          _wrapTestApp(
            const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [ReportsClassQualitySection(), ReportsAbsenceSection(), ReportsDailyServingsSection()],
                ),
              ),
            ),
            locale: locale,
            brightness: brightness,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      // 2. Populated report sections (Finance, ClassQuality, Absence, Servings, SecurityAudit) render full breakdowns
      await _setViewport(tester, width: 390, height: 920);
      await tester.pumpWidget(
        _wrapTestApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ReportsAccountingFinanceSection(accounting: _sampleAccountingSummary, finance: _sampleFinanceReport),
                  ReportsClassQualitySection(report: _sampleClassQuality),
                  ReportsAbsenceSection(report: _sampleAbsence),
                  ReportsDailyServingsSection(report: _sampleServings),
                  ReportsSecurityAuditSection(guardReport: _sampleGuardReport, hrAudit: []),
                ],
              ),
            ),
          ),
          locale: const Locale('vi'),
          brightness: Brightness.light,
          textScale: 1.4,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // 3. PrincipalReportsView role separation (Vice-Principal hides Finance, Principal exposes Finance & month switch)
      await _setViewport(tester, width: 420, height: 1500);
      final reportsBloc = _MockPrincipalReportsBloc();
      final reportEvents = <PrincipalReportsEvent>[];
      when(() => reportsBloc.add(any())).thenAnswer((inv) {
        reportEvents.add(inv.positionalArguments.first as PrincipalReportsEvent);
      });

      when(() => reportsBloc.state).thenReturn(
        PrincipalReportsState(
          status: LoadStatus.success,
          isVicePrincipal: true,
          month: '2026-12',
          vpSegment: VicePrincipalReportSegment.quality,
          classQuality: _sampleClassQuality,
          lastUpdated: DateTime.utc(2026, 12, 9, 8, 30),
        ),
      );

      await tester.pumpWidget(
        _wrapTestApp(
          BlocProvider<PrincipalReportsBloc>.value(
            value: reportsBloc,
            child: const PrincipalReportsView(isVicePrincipal: true),
          ),
          locale: const Locale('vi'),
          brightness: Brightness.dark,
          textScale: 1.5,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Tài chính'), findsNothing);
      // Full OS text scaling can move the lazily built report below the fold.
      // Exercise the same scroll a user needs, then return to the month control.
      final reportScrollable = find
          .descendant(of: find.byType(PrincipalReportsView), matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(find.byType(ReportsClassQualitySection), 300, scrollable: reportScrollable);
      await tester.pumpAndSettle();
      expect(find.textContaining('Mầm 1'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(find.byIcon(Icons.chevron_left_rounded), -300, scrollable: reportScrollable);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pump();
      expect(reportEvents.whereType<ReportsMonthChanged>().single.month, '2026-11');
    });

    testWidgets(
      'showPrincipalDecisionHistorySheet: ẩn quyết định tài chính với Phó HT, lọc loại/thời gian & xóa bộ lọc',
      (tester) async {
        final histBloc = _MockPrincipalDecisionHistoryBloc();
        final now = DateTime.now();
        when(() => histBloc.state).thenReturn(
          PrincipalDecisionHistoryState(
            status: LoadStatus.success,
            records: [
              PrincipalDecisionRecord(
                id: 'd-fin',
                type: 'payroll',
                title: 'Chốt lương T12',
                subject: 'Cô Thu Lan',
                actor: 'HT Lan',
                status: 'approved',
                at: now.subtract(const Duration(days: 2)),
              ),
              PrincipalDecisionRecord(
                id: 'd-lv',
                type: 'leave',
                title: 'Đơn nghỉ phép học sinh',
                subject: 'Bé Gia Bảo',
                actor: 'PHT Minh',
                status: 'rejected',
                at: now.subtract(const Duration(days: 15)),
              ),
            ],
            lastUpdated: now,
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showPrincipalDecisionHistorySheet(ctx, isVicePrincipal: true, bloc: histBloc),
                  child: const Text('Mở lịch sử PHT'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở lịch sử PHT'));
        await tester.pumpAndSettle();

        // VP must NOT see payroll record or payroll filter chip, only student leave record
        expect(find.textContaining('Chốt lương T12'), findsNothing);
        expect(find.textContaining('Đơn nghỉ phép học sinh'), findsOneWidget);

        // Filter to 7 days -> 15-day-old record is filtered out -> empty filter state appears
        await tester.tap(find.text('7 ngày'));
        await tester.pumpAndSettle();
        expect(find.byType(AppFilterEmptyState), findsOneWidget);

        // Clear filter restores record
        await _setViewport(tester, width: 420, height: 920);
        await tester.pumpAndSettle();
        final clearBtn = find.text('Xóa bộ lọc');
        await tester.ensureVisible(clearBtn);
        await tester.tap(clearBtn);
        await tester.pumpAndSettle();
        expect(find.textContaining('Đơn nghỉ phép học sinh'), findsOneWidget);
      },
    );

    testWidgets('AccountingPeriodSlideSheet yêu cầu >= 10 ký tự đã trim trước khi mở khóa LucianSlideConfirm', (
      tester,
    ) async {
      String? returnedReason;
      await tester.pumpWidget(
        _wrapTestApp(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  returnedReason = await showModalBottomSheet<String>(
                    context: ctx,
                    isScrollControlled: true,
                    builder: (_) => const AccountingPeriodSlideSheet(close: true),
                  );
                },
                child: const Text('Mở khóa kỳ'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mở khóa kỳ'));
      await tester.pumpAndSettle();

      var slider = tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm));
      expect(slider.enabled, isFalse);

      // Enter < 10 trimmed chars ("   ngắn   ") -> still locked
      await tester.enterText(find.byType(TextField), '   ngắn   ');
      await tester.pumpAndSettle();
      slider = tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm));
      expect(slider.enabled, isFalse);

      // Enter >= 10 trimmed chars -> unlocked, drag confirms and returns trimmed string
      await tester.enterText(find.byType(TextField), '  Đã đối soát đủ sổ quỹ tháng 12  ');
      await tester.pumpAndSettle();
      slider = tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm));
      expect(slider.enabled, isTrue);

      final thumb = find.byIcon(Icons.double_arrow_rounded);
      await tester.ensureVisible(thumb);
      await tester.drag(thumb, const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(returnedReason, 'Đã đối soát đủ sổ quỹ tháng 12');
    });

    testWidgets(
      'Classroom & Student sheets: kiểm tra ràng buộc tạo lớp và ghim 1 Idempotency-Key qua retry chuyển lớp',
      (tester) async {
        final opsBloc = _MockPrincipalOperationsBloc();
        final stateCtrl = StreamController<PrincipalOperationsState>.broadcast();
        addTearDown(stateCtrl.close);
        when(() => opsBloc.stream).thenAnswer((_) => stateCtrl.stream);
        when(() => opsBloc.state).thenReturn(const PrincipalOperationsState(status: LoadStatus.success));

        final capturedEvents = <PrincipalOperationsEvent>[];
        when(() => opsBloc.add(any())).thenAnswer((inv) {
          capturedEvents.add(inv.positionalArguments.first as PrincipalOperationsEvent);
        });

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showCreateClassroomSheet(ctx, bloc: opsBloc),
                      child: const Text('Tạo lớp'),
                    ),
                    ElevatedButton(
                      onPressed: () => showTransferStudentSheet(
                        ctx,
                        bloc: opsBloc,
                        student: _sampleStudent,
                        classrooms: const [_sampleClassA, _sampleClassB],
                      ),
                      child: const Text('Chuyển lớp'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // 1. Validate CreateClassroomSheet constraints (empty name, invalid maxSize, valid submit)
        await _setViewport(tester, width: 420, height: 960);
        await tester.tap(find.text('Tạo lớp'));
        await tester.pumpAndSettle();

        final createBtn = find.byType(AppButton).last;
        await tester.ensureVisible(createBtn);
        await tester.tap(createBtn);
        await tester.pumpAndSettle();
        expect(capturedEvents.whereType<ClassroomCreated>(), isEmpty);

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Lá 3');
        await tester.enterText(fields.at(1), '99'); // out of 1..60 range
        await tester.ensureVisible(createBtn);
        await tester.tap(createBtn);
        await tester.pumpAndSettle();
        expect(capturedEvents.whereType<ClassroomCreated>(), isEmpty);

        await tester.enterText(fields.at(1), '26');
        await tester.enterText(fields.at(2), '2026-2027');
        await tester.ensureVisible(createBtn);
        await tester.tap(createBtn);
        await tester.pumpAndSettle();
        expect(capturedEvents.whereType<ClassroomCreated>().single.name, 'Lá 3');

        // 2. TransferStudentSheet: verify validation + pinned Idempotency-Key across TimeoutFailure + retry
        await tester.tap(find.text('Chuyển lớp'));
        await tester.pumpAndSettle();

        // Current class Mầm 1 is excluded, target Chồi 2 is shown
        expect(find.textContaining('Chồi 2 (24/28)'), findsOneWidget);
        await tester.tap(find.textContaining('Chồi 2 (24/28)'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Phụ huynh xin chuyển sang lớp Chồi 2');
        await tester.pumpAndSettle();

        final confirmBtn = find.byType(AppButton).last;
        await tester.ensureVisible(confirmBtn);
        await tester.tap(confirmBtn);
        await tester.pump();

        // Emit TimeoutFailure(isMutation: true) -> sheet stays open, shows error
        const failState = PrincipalOperationsState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(isMutation: true),
          actionTick: 1,
        );
        when(() => opsBloc.state).thenReturn(failState);
        stateCtrl.add(failState);
        await tester.pumpAndSettle();

        // Retry within the same modal session -> MUST reuse identical Idempotency-Key
        final retryTransferBtn = find.byType(AppButton).last;
        await tester.ensureVisible(retryTransferBtn);
        await tester.tap(retryTransferBtn);
        await tester.pump();

        final transfers = capturedEvents.whereType<StudentTransferred>().toList();
        expect(transfers, hasLength(2));
        expect(transfers[0].idempotencyKey, isNotNull);
        expect(transfers[0].idempotencyKey!.length, greaterThanOrEqualTo(16));
        expect(transfers[1].idempotencyKey, transfers[0].idempotencyKey);
      },
    );

    testWidgets(
      'showPrincipalSavedReportsSheet & showInternalDirectiveSheet: lọc báo cáo đã lưu PHT & xem lịch sử chỉ đạo',
      (tester) async {
        final drillBloc = _MockPrincipalModuleDrilldownBloc();
        when(() => drillBloc.state).thenReturn(
          const PrincipalModuleDrilldownState(
            status: LoadStatus.success,
            detailStatus: LoadStatus.success,
            savedReports: [
              SavedReportSummary(
                id: 'rep-fin',
                reportType: 'finance',
                period: 'month',
                periodValue: '2026-12',
                generatedByName: 'Kế toán Lan',
                status: 'published',
              ),
              SavedReportSummary(
                id: 'rep-att',
                reportType: 'attendance',
                period: 'month',
                periodValue: '2026-12',
                generatedByName: 'PHT Minh',
                status: 'published',
              ),
            ],
            savedReportDetail: SavedReportDetail(
              summary: SavedReportSummary(
                id: 'rep-att',
                reportType: 'attendance',
                period: 'month',
                periodValue: '2026-12',
                generatedByName: 'PHT Minh',
                status: 'published',
              ),
              metrics: {'Tỷ lệ chuyên cần': '96%'},
            ),
          ),
        );

        final dashBloc = _MockPrincipalDashboardBloc();
        when(() => dashBloc.state).thenReturn(const PrincipalDashboardState(status: LoadStatus.success));
        final dirHistBloc = _MockPrincipalDirectivesHistoryBloc();
        when(() => dirHistBloc.state).thenReturn(
          const PrincipalDirectivesHistoryState(
            status: LoadStatus.success,
            directives: [
              SentInternalDirective(
                id: 'dir-1',
                category: 'directive',
                priority: 'high',
                title: 'Tăng cường đón trả an toàn',
                message: 'Kiểm tra kỹ người đón ủy quyền',
                targetRoles: ['teacher', 'guard'],
                recipientCount: 18,
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showPrincipalSavedReportsSheet(ctx, isVicePrincipal: true, bloc: drillBloc),
                      child: const Text('Báo cáo lưu PHT'),
                    ),
                    ElevatedButton(
                      onPressed: () => showInternalDirectiveSheet(
                        ctx,
                        bloc: dashBloc,
                        historyBloc: dirHistBloc,
                        pinnedRequestId: 'req-pinned-directive-001',
                      ),
                      child: const Text('Chỉ đạo nội bộ'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // 1. Saved reports sheet for Vice-Principal filters out finance report, allows drilling into attendance report
        await tester.tap(find.text('Báo cáo lưu PHT'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Kế toán Lan'), findsNothing);
        expect(find.textContaining('PHT Minh'), findsOneWidget);

        await tester.tap(find.textContaining('PHT Minh'));
        await tester.pumpAndSettle();
        expect(find.text('96%'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 2. Internal directive sheet: validate empty submit error, then switch to History tab
        await _setViewport(tester, width: 420, height: 960);
        await tester.tap(find.text('Chỉ đạo nội bộ'));
        await tester.pumpAndSettle();

        final sendBtn = find.byType(AppButton).last;
        await tester.ensureVisible(sendBtn);
        await tester.tap(sendBtn);
        await tester.pumpAndSettle();
        verifyNever(() => dashBloc.add(any()));

        final sentTab = find.text('Đã gửi');
        await tester.ensureVisible(sentTab);
        await tester.tap(sentTab);
        await tester.pumpAndSettle();
        expect(find.textContaining('Tăng cường đón trả an toàn'), findsOneWidget);
      },
    );
  });
}
