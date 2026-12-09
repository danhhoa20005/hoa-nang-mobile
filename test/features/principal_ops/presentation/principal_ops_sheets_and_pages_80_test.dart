import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_module_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_drilldown_repository.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_incident_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_menu_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_module_drilldown_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_action_dialogs.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_action_dialogs.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_alerts_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approval_detail_helpers.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approval_labels.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approvals_alerts_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approvals_body.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approvals_recovery_and_filter.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_attendance_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_finance_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_hr_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_incident_detail_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_kitchen_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_menu_detail_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockPrincipalDrilldownRepo extends Mock implements PrincipalDrilldownRepository {}

class _MockApprovalsBloc extends MockBloc<PrincipalApprovalsEvent, PrincipalApprovalsState>
    implements PrincipalApprovalsBloc {}

class _MockOperationsBloc extends MockBloc<PrincipalOperationsEvent, PrincipalOperationsState>
    implements PrincipalOperationsBloc {}

const _selfPayroll = PayrollApprovalItem(
  id: 'pr-self',
  employeeCode: 'HT-01',
  employeeName: 'HT Nguyễn Lan',
  departmentName: 'Ban Giám hiệu',
  payrollRole: 'principal',
  month: 12,
  year: 2026,
  grossSalary: 18000000,
  netSalary: 16200000,
  status: 'reviewed',
  employeeUserId: 'user-prin-1',
  actualWorkDays: 26,
);

const _confirmedPayroll = PayrollApprovalItem(
  id: 'pr-conf',
  employeeCode: 'GV-02',
  employeeName: 'Cô Thu Thảo',
  departmentName: '',
  payrollRole: 'teacher',
  month: 12,
  year: 2026,
  grossSalary: 11000000,
  netSalary: 9800000,
  status: 'confirmed',
  employeeUserId: 'user-gv-2',
  actualWorkDays: 25,
);

final _pendingExpense = OperatingExpenseApprovalItem(
  id: 'exp-1',
  category: 'utilities',
  payee: 'Điện lực TP.HCM',
  description: 'Tiền điện tháng 12',
  amount: 4200000,
  status: 'pending',
  requestedById: 'user-acct-1',
  requestedByName: 'KT Minh',
  createdAt: DateTime.utc(2026, 12, 5),
);

const _selfExpense = OperatingExpenseApprovalItem(
  id: 'exp-self',
  category: 'services',
  payee: 'Nhà cung cấp A',
  description: 'Đề xuất tự tạo',
  amount: 1500000,
  status: 'pending',
  requestedById: 'user-prin-1',
  requestedByName: 'HT Nguyễn Lan',
);

final _pendingRefund = RefundApprovalItem(
  id: 'rf-1',
  invoiceId: 'INV-12',
  studentName: 'Bé Trần Minh Khôi',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  amount: 350000,
  reason: 'Nghỉ phép có xác nhận y tế',
  status: 'pending',
  requestedById: 'user-acct-1',
  requestedByName: 'KT Minh',
  createdAt: DateTime.utc(2026, 12, 6),
);

final _staffLeave = StaffLeaveApprovalItem(
  id: 'sl-1',
  employeeCode: 'GV-05',
  employeeName: 'Cô Ngọc Mai',
  departmentName: 'Khối Chồi',
  leaveType: 'sick',
  totalDays: 2,
  reason: 'Khám sức khỏe định kỳ',
  status: 'pending',
  startDate: DateTime.utc(2026, 12, 10),
  endDate: DateTime.utc(2026, 12, 11),
);

final _tkCorrection = TimekeepingCorrectionItem(
  id: 'corr-1',
  userId: 'user-gv-5',
  employeeName: 'Cô Ngọc Mai',
  adjustmentType: 'MISSING_CHECK_IN',
  requestedTime: '07:15',
  reason: 'Quên chấm vân tay đầu giờ',
  status: 'pending',
  version: 2,
  workDate: DateTime.utc(2026, 12, 8),
);

final _weeklyMenu = WeeklyMenuApprovalItem(
  id: 'menu-1',
  className: 'Khối Mầm',
  schoolYear: '2026-2027',
  weekNumber: 50,
  status: 'pending_approval',
  createdById: 'user-chef-1',
  createdByName: 'Bếp trưởng Hùng',
  allergyWarningCount: 1,
  startDate: DateTime.utc(2026, 12, 7),
  endDate: DateTime.utc(2026, 12, 11),
);

final _kitchenRequest = KitchenRequestApprovalItem(
  id: 'kreq-1',
  requestCode: 'KB-2026-19',
  requestType: 'ingredient_purchase',
  title: 'Bổ sung sữa hạt cho trẻ dị ứng đạm bò',
  requestedByName: 'Bếp trưởng Hùng',
  totalEstimatedCost: 1850000,
  priority: 'urgent',
  status: 'pending',
  itemCount: 1,
  items: const [
    ApprovalLineItem(name: 'Sữa hạt hữu cơ', quantity: 20, unit: 'hộp', estimatedCost: 1850000, notes: 'Không đường'),
  ],
  neededByDate: DateTime.utc(2026, 12, 10),
  createdAt: DateTime.utc(2026, 12, 8),
);

final _procurementRequest = ProcurementRequestApprovalItem(
  id: 'preq-1',
  requesterName: 'Cô Thu Thảo',
  requesterDepartment: 'Khối Chồi',
  category: 'stationery',
  reason: 'Học liệu chủ đề mùa xuân',
  totalEstimatedCost: 950000,
  urgency: 'high',
  status: 'pending',
  itemCount: 1,
  items: const [ApprovalLineItem(name: 'Giấy màu mỹ thuật', quantity: 10, unit: 'xấp', estimatedCost: 950000)],
  neededByDate: DateTime.utc(2026, 12, 12),
  createdAt: DateTime.utc(2026, 12, 8),
);

const _studentLeave = StudentLeaveItem(
  id: 'stulv-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  requesterName: 'PH Nguyễn Nam',
  startDate: '2026-12-10',
  endDate: '2026-12-11',
  reason: 'Bé đi khám răng định kỳ',
  status: 'pending',
  reviewNote: 'Đã báo giáo viên lớp',
);

const _parentFeedback = ParentFeedbackItem(
  id: 'fb-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  parentName: 'PH Nguyễn Nam',
  category: 'nutrition',
  subject: 'Góp ý khẩu phần chiều',
  message: 'Mong nhà trường bổ sung thêm sữa hạt ấm',
  status: 'in_progress',
  response: 'Nhà trường đã chuyển bộ phận dinh dưỡng',
);

final _profileChangeWithMap = ProfileChangeRequestItem(
  id: 'pc-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  requesterName: 'PH Nguyễn Nam',
  changedFields: const ['emergencyContact', 'address'],
  changes: const {'emergencyContact': '0912333444', 'address': '12 Hoa Nắng, Q.3'},
  status: 'pending',
  reviewNote: 'Cập nhật địa chỉ mới',
  createdAt: DateTime.utc(2026, 12, 8),
);

const _profileChangeFieldsOnly = ProfileChangeRequestItem(
  id: 'pc-2',
  studentName: 'Bé Lê Bảo Ngọc',
  className: 'Chồi 2',
  requesterName: 'PH Lê Hương',
  changedFields: ['allergies'],
  status: 'approved',
);

final _seriousUnackedIncident = SecurityIncidentItem(
  id: 'inc-serious',
  incidentDate: '2026-12-09',
  category: 'invalid_picker',
  severity: 'emergency',
  location: 'Cổng chính A',
  description: 'Người đến đón không có trong danh sách ủy quyền',
  status: 'open',
  reportedByName: 'BV Quốc Tuấn',
  occurredAt: DateTime.utc(2026, 12, 9, 9, 45),
  actionTaken: 'Đã giữ bé tại phòng trực và gọi phụ huynh xác minh',
  studentName: 'Bé Trần Minh Khôi',
  managementNotes: [
    IncidentManagementNote(
      authorName: 'HT Nguyễn Lan',
      authorRole: 'principal',
      note: 'Yêu cầu xác thực OTP chính chủ từ mẹ bé',
      createdAt: DateTime.utc(2026, 12, 9, 9, 50),
    ),
  ],
);

const _activeEmergency = EmergencyModeInfo(
  id: 'em-1',
  level: 'security',
  title: 'Khóa cổng kiểm soát người lạ',
  instructions: 'Tạm dừng bàn giao cổng phụ cho đến khi xác minh hoàn tất',
  status: 'active',
  activatedByName: 'BV Quốc Tuấn',
);

const _sampleSummary = ExecutiveSummary(
  workspaceMode: 'principal',
  selectedMonth: '2026-12',
  today: '2026-12-09',
  actorName: 'HT Nguyễn Lan',
  actorPositionLabel: 'Hiệu trưởng',
  campus: 'Cơ sở Chính',
  students: StudentAttendanceOverview(
    totalEnrolled: 50,
    totalClassrooms: 2,
    totalCapacity: 55,
    occupancyRate: 91,
    attendedToday: 45,
    presentToday: 43,
    lateToday: 2,
    excusedAbsentToday: 3,
    unexcusedAbsentToday: 1,
    notCheckedInToday: 1,
    pickedUpToday: 5,
    atSchoolWaitingPickup: 40,
    todayAttendanceRate: 90,
    classesCompletedAttendance: 1,
    classesWithDailyCare: 2,
    nurseryBlock: AttendanceBlockStat(label: '', enrolled: 20, attendedToday: 18, rate: 90),
    kindergartenBlock: AttendanceBlockStat(label: '', enrolled: 30, attendedToday: 27, rate: 90),
    byClass: [
      ClassAttendanceSummaryItem(
        classroomId: 'cls-1',
        className: 'Lớp Mầm 1',
        ageGroup: '3-4',
        ageBucket: 'kindergarten',
        homeroomTeacherName: 'Cô Thu Lan',
        enrolled: 25,
        capacity: 28,
        attendedToday: 22,
        presentToday: 21,
        lateToday: 1,
        absentToday: 2,
        notCheckedInToday: 1,
        pickedUpToday: 2,
        waitingPickupToday: 20,
        allergyCount: 2,
        attendanceRate: 88,
        hasDailyCareToday: true,
      ),
    ],
  ),
  hr: HrPayrollOverview(
    totalStaff: 18,
    activeStaffCount: 18,
    checkedInStaffToday: 16,
    lateStaffToday: 1,
    shortageClassCount: 1,
    missingTeacherTotal: 1,
    pendingLeaveCount: 2,
    onLeaveStaffCount: 1,
    payrollTotalNet: 165000000,
    payrollPendingCount: 1,
    payrollPendingAmount: 9800000,
  ),
  boarding: BoardingOverview(
    activeMenuName: 'Thực đơn Tuần 50',
    hasApprovedMenuToday: true,
    plannedMealsToday: 45,
    cookedMealsToday: 45,
    deliveredMealsToday: 44,
    receivedMealsToday: 44,
    mealDiscrepanciesCount: 1,
    storedSamplesCount: 3,
    heldInspectionsCount: 1,
    isSample24hComplete: false,
    allergyStudentCount: 2,
    nearExpiryCount: 1,
  ),
  finance: FinanceOverview(
    month: '2026-12',
    period: '12-2026',
    totalBilled: 180000000,
    totalCollected: 150000000,
    totalRemaining: 30000000,
    overdueDebt: 4500000,
    collectionRate: 83,
    tuitionIncome: 150000000,
    totalOutflow: 95000000,
    netCashflow: 55000000,
  ),
  executiveApprovals: [
    ApprovalCounterItem(key: 'payroll', label: 'Bảng lương tháng', count: 2, amount: 26000000),
    ApprovalCounterItem(key: 'expense', label: 'Đề xuất chi vận hành', count: 1, amount: 4200000),
    ApprovalCounterItem(key: 'leave', label: 'Đơn nghỉ phép NS', count: 1),
    ApprovalCounterItem(key: 'menu', label: 'Thực đơn tuần', count: 1),
    ApprovalCounterItem(key: 'profile', label: 'Đổi hồ sơ HS', count: 1),
    ApprovalCounterItem(key: 'feedback', label: 'Góp ý PH', count: 1),
  ],
);

Future<void> _setViewport(WidgetTester tester, {double width = 640, double height = 1800}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _cleanupWidgetTest(WidgetTester tester, [List<BlocBase<Object?>> blocs = const []]) async {
  clearLucianPopupToasts();
  await tester.pumpWidget(const SizedBox.shrink());
  for (final b in blocs) {
    unawaited(b.close());
  }
  await tester.pump();
}

Widget _wrapApp(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, nav) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: nav!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(const ApprovalsRefreshed());
    registerFallbackValue(const OperationsStarted());
  });

  group('ApprovalActionDialogs & OpsActionDialogs behavioral dispatch contracts', () {
    testWidgets('dispatches every approval, rejection, reopen & slide-period action to BLoCs', (tester) async {
      await _setViewport(tester, width: 640, height: 1400);

      final approvalsBloc = _MockApprovalsBloc();
      final opsBloc = _MockOperationsBloc();
      when(() => approvalsBloc.state).thenReturn(const PrincipalApprovalsState(status: LoadStatus.success));
      when(() => opsBloc.state).thenReturn(const PrincipalOperationsState(status: LoadStatus.success));

      final dispatchedApprovals = <PrincipalApprovalsEvent>[];
      final dispatchedOps = <PrincipalOperationsEvent>[];
      when(() => approvalsBloc.add(any())).thenAnswer((inv) {
        dispatchedApprovals.add(inv.positionalArguments.first as PrincipalApprovalsEvent);
      });
      when(() => opsBloc.add(any())).thenAnswer((inv) {
        dispatchedOps.add(inv.positionalArguments.first as PrincipalOperationsEvent);
      });

      late BuildContext hostCtx;
      await tester.pumpWidget(
        _wrapApp(
          MultiBlocProvider(
            providers: [
              BlocProvider<PrincipalApprovalsBloc>.value(value: approvalsBloc),
              BlocProvider<PrincipalOperationsBloc>.value(value: opsBloc),
            ],
            child: Builder(
              builder: (ctx) {
                hostCtx = ctx;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(hostCtx);

      Future<void> runConfirmDialog(Future<void> Function() open, String confirmText) async {
        unawaited(open());
        await tester.pumpAndSettle();
        await tester.tap(find.text(confirmText));
        await tester.pumpAndSettle();
      }

      Future<void> runReasonDialog(Future<void> Function() open, String reasonText, String confirmText) async {
        unawaited(open());
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, reasonText);
        await tester.pumpAndSettle();
        await tester.tap(find.text(confirmText));
        await tester.pumpAndSettle();
      }

      // 1. ApprovalActionDialogs
      await runConfirmDialog(
        () => ApprovalActionDialogs.confirmPayroll(hostCtx, _confirmedPayroll),
        l10n.prinConfirmApprove,
      );
      await runReasonDialog(
        () => ApprovalActionDialogs.reopenPayroll(hostCtx, _confirmedPayroll),
        'Cần đối chiếu lại phụ cấp đứng lớp tháng 12',
        l10n.prinReopenPayslipBtn,
      );

      // AccountingPeriodSlideSheet via togglePeriod
      unawaited(ApprovalActionDialogs.togglePeriod(hostCtx, true));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Đã hoàn tất đối soát toàn bộ sổ quỹ tháng 12');
      await tester.pumpAndSettle();
      tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm)).onConfirmed();
      await tester.pumpAndSettle();

      await runConfirmDialog(
        () => ApprovalActionDialogs.reviewExpense(hostCtx, _pendingExpense, true),
        l10n.commonApprove,
      );
      await runReasonDialog(
        () => ApprovalActionDialogs.reviewExpense(hostCtx, _pendingExpense, false),
        'Thiếu hóa đơn GTGT đính kèm',
        l10n.commonReject,
      );
      await runConfirmDialog(
        () => ApprovalActionDialogs.reviewRefund(hostCtx, _pendingRefund, true),
        l10n.commonApprove,
      );
      await runConfirmDialog(
        () => ApprovalActionDialogs.reviewStaffLeave(hostCtx, _staffLeave, true),
        l10n.commonApprove,
      );
      await runReasonDialog(
        () => ApprovalActionDialogs.reviewCorrection(hostCtx, _tkCorrection, false),
        'Chưa khớp nhật ký trực cổng',
        l10n.commonReject,
      );
      await runConfirmDialog(() => ApprovalActionDialogs.reviewMenu(hostCtx, _weeklyMenu, true), l10n.commonApprove);
      await runConfirmDialog(
        () => ApprovalActionDialogs.reviewKitchenReq(hostCtx, _kitchenRequest, true),
        l10n.commonApprove,
      );
      await runReasonDialog(
        () => ApprovalActionDialogs.reviewProcurementReq(hostCtx, _procurementRequest, false),
        'Chuyển sang dự toán quý sau',
        l10n.commonReject,
      );
      await runConfirmDialog(
        () => ApprovalActionDialogs.reviewVpStudentLeave(hostCtx, _studentLeave, true),
        l10n.commonApprove,
      );
      await runReasonDialog(
        () => ApprovalActionDialogs.respondVpFeedback(hostCtx, _parentFeedback),
        'Cảm ơn phụ huynh, trường đã bổ sung thực đơn chiều.',
        l10n.prinSendResponse,
      );
      await runConfirmDialog(
        () => ApprovalActionDialogs.reviewVpProfile(hostCtx, _profileChangeWithMap, true),
        l10n.commonApprove,
      );

      expect(dispatchedApprovals.whereType<PayrollConfirmed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<PayrollReopened>(), hasLength(1));
      expect(dispatchedApprovals.whereType<AccountingPeriodToggled>(), hasLength(1));
      expect(dispatchedApprovals.whereType<OperatingExpenseReviewed>(), hasLength(2));
      expect(dispatchedApprovals.whereType<RefundRequestReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<StaffLeaveReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<TimekeepingCorrectionReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<MenuReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<KitchenRequestReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<ProcurementRequestReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<VpStudentLeaveReviewed>(), hasLength(1));
      expect(dispatchedApprovals.whereType<VpFeedbackResponded>(), hasLength(1));
      expect(dispatchedApprovals.whereType<VpProfileChangeReviewed>(), hasLength(1));

      // 2. OpsActionDialogs
      await runConfirmDialog(
        () => OpsActionDialogs.reviewStudentLeave(hostCtx, _studentLeave, true),
        l10n.prinApproveRequest,
      );
      await runReasonDialog(
        () => OpsActionDialogs.reviewStudentLeave(hostCtx, _studentLeave, false),
        'Cần bổ sung ngày nghỉ cụ thể',
        l10n.commonReject,
      );
      await runReasonDialog(
        () => OpsActionDialogs.respondFeedback(hostCtx, _parentFeedback),
        'Ban Giám hiệu đã tiếp nhận và điều chỉnh.',
        l10n.prinSendResponse,
      );
      await runConfirmDialog(
        () => OpsActionDialogs.reviewProfileChange(hostCtx, _profileChangeWithMap, true),
        l10n.commonApprove,
      );
      await runReasonDialog(
        () => OpsActionDialogs.reviewProfileChange(hostCtx, _profileChangeWithMap, false),
        'Số điện thoại khẩn cấp chưa đủ 10 chữ số',
        l10n.commonReject,
      );
      await runReasonDialog(
        () => OpsActionDialogs.closeIncident(hostCtx, _seriousUnackedIncident),
        'Đã bàn giao an toàn cho mẹ bé có xác minh CCCD',
        l10n.prinConfirmClose,
      );
      await runReasonDialog(
        () => OpsActionDialogs.resolveEmergency(hostCtx, _activeEmergency),
        'Tình huống cổng chính đã kiểm soát hoàn toàn',
        l10n.prinEndEmergencyBtn,
      );

      expect(dispatchedOps.whereType<OpsStudentLeaveReviewed>(), hasLength(2));
      expect(dispatchedOps.whereType<OpsFeedbackResponded>(), hasLength(1));
      expect(dispatchedOps.whereType<OpsProfileChangeReviewed>(), hasLength(2));
      expect(dispatchedOps.whereType<SecurityIncidentClosed>(), hasLength(1));
      expect(dispatchedOps.whereType<OpsEmergencyResolved>(), hasLength(1));

      await _cleanupWidgetTest(tester);
    });
  });

  group('PrincipalApprovalDetailSheets & MenuDetailSheet self-approval & line-item guards', () {
    testWidgets('opens all 10 PR03 detail sheet variants & enforces self-request / status locks', (tester) async {
      await _setViewport(tester, width: 640, height: 1500);

      final drillRepo = _MockPrincipalDrilldownRepo();
      when(() => drillRepo.getMenuDetail(any())).thenAnswer(
        (_) async => const Result.success(
          WeeklyMenuDetail(
            id: 'menu-1',
            className: 'Khối Mầm',
            schoolYear: '2026-2027',
            weekNumber: 50,
            status: 'pending_approval',
            dietaryType: 'standard',
            createdByName: 'Bếp trưởng Hùng',
            medicalNotes: 'Lưu ý bé dị ứng hải sản',
            allergensExcluded: ['Tôm', 'Đậu phộng'],
            allergyWarnings: [
              MenuAllergyWarningAlert(studentName: 'Bé Minh Khôi', dishName: 'Cháo tôm', allergenMatched: 'Tôm'),
            ],
            days: [
              WeeklyMenuDayMeal(
                dayOfWeek: 'monday',
                breakfast: ['Cháo yến mạch'],
                morningSnack: ['Chuối chín'],
                lunch: ['Cơm mềm', 'Thịt gà hầm củ quả'],
                afternoonSnack: ['Sữa hạt ấm'],
                totalCalories: 920,
              ),
            ],
          ),
        ),
      );

      final menuBloc = PrincipalMenuDetailBloc(drillRepo);

      late BuildContext hostCtx;
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) {
              hostCtx = ctx;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(hostCtx);

      Future<void> openAndClose(Future<void> Function() opener, String expectedText) async {
        unawaited(opener());
        await tester.pumpAndSettle();
        expect(find.textContaining(expectedText), findsWidgets);
        Navigator.of(hostCtx).pop();
        await tester.pumpAndSettle();
      }

      await openAndClose(
        () => PrincipalApprovalDetailSheets.payroll(
          hostCtx,
          item: _selfPayroll,
          isSelf: true,
          busy: false,
          onConfirm: () {},
          onReopen: () {},
        ),
        l10n.prinNoSelfApproveOwnPayroll,
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.payroll(
          hostCtx,
          item: _confirmedPayroll,
          isSelf: false,
          busy: false,
          onConfirm: () {},
          onReopen: () {},
        ),
        'Cô Thu Thảo',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.expense(
          hostCtx,
          item: _selfExpense,
          isSelf: true,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        l10n.prinNoSelfApproveProposal,
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.refund(
          hostCtx,
          item: _pendingRefund,
          isSelf: true,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        l10n.prinNoSelfApproveRequest,
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.staffLeave(
          hostCtx,
          item: _staffLeave,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        'Cô Ngọc Mai',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.correction(
          hostCtx,
          item: _tkCorrection,
          isSelf: true,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        l10n.prinNoSelfApproveOwnCorrection,
      );
      await openAndClose(
        () => showPrincipalMenuDetailSheet(
          hostCtx,
          item: _weeklyMenu,
          isSelf: false,
          busy: false,
          bloc: menuBloc,
          onApprove: () {},
          onReturn: () {},
        ),
        'Cháo yến mạch',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.kitchenRequest(
          hostCtx,
          item: _kitchenRequest,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        'Sữa hạt hữu cơ',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.procurement(
          hostCtx,
          item: _procurementRequest,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        'Giấy màu mỹ thuật',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.studentLeave(
          hostCtx,
          item: _studentLeave,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        'Bé Nguyễn Gia Bảo',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.profileChange(
          hostCtx,
          item: _profileChangeWithMap,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        '0912333444',
      );
      await openAndClose(
        () => PrincipalApprovalDetailSheets.profileChange(
          hostCtx,
          item: _profileChangeFieldsOnly,
          busy: false,
          onApprove: () {},
          onReject: () {},
        ),
        'Bé Lê Bảo Ngọc',
      );

      await _cleanupWidgetTest(tester, [menuBloc]);
    });
  });

  group('PrincipalApprovalsBody, PrincipalAlertsSheet & PrincipalApprovalsAndAlertsSection', () {
    testWidgets('PrincipalApprovalsBody renders Principal & VP segments, self-locks, salary mask & recovery banners', (
      tester,
    ) async {
      await _setViewport(tester, width: 640, height: 2200);

      final approvalsBloc = _MockApprovalsBloc();
      final fullState = PrincipalApprovalsState(
        status: LoadStatus.success,
        month: '2026-12',
        payrolls: const [_selfPayroll, _confirmedPayroll],
        operatingExpenses: [_pendingExpense, _selfExpense],
        refunds: [_pendingRefund],
        accountingPeriod: const AccountingPeriodInfo(
          month: '2026-12',
          status: 'open',
          revision: 2,
          sourceChanged: true,
          lastActorName: 'HT Nguyễn Lan',
        ),
        staffLeaves: [_staffLeave],
        timekeepingCorrections: [_tkCorrection],
        menus: [_weeklyMenu],
        kitchenRequests: [_kitchenRequest],
        procurementRequests: [_procurementRequest],
        studentLeaves: const [_studentLeave],
        parentFeedbacks: const [_parentFeedback],
        profileChanges: [_profileChangeWithMap, _profileChangeFieldsOnly],
      );
      when(() => approvalsBloc.state).thenReturn(fullState);

      var clearedSearch = 0;
      await tester.pumpWidget(
        _wrapApp(
          BlocProvider<PrincipalApprovalsBloc>.value(
            value: approvalsBloc,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  PrincipalWriteRecoveryBanner(
                    failure: const ConflictFailure(message: 'Xung đột phiên bản hồ sơ'),
                    onReload: () {},
                  ),
                  PrincipalWriteRecoveryBanner(
                    failure: const TimeoutFailure(message: 'Quá hạn phản hồi máy chủ'),
                    onReload: () {},
                  ),
                  PrincipalApprovalsBody(
                    isVicePrincipal: false,
                    currentUserId: 'user-prin-1',
                    currentEmployeeCode: 'HT-01',
                    state: fullState,
                    busy: false,
                    query: '',
                    subFilter: 'all',
                    onClearSearch: () => clearedSearch++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(PrincipalApprovalsBody)));
      expect(find.text(l10n.prinSourceChangedTitle), findsOneWidget);
      expect(find.textContaining('***'), findsWidgets);

      // Toggle salary reveal on ApprovalFinanceSection -> then hide again so no 60s timer stays pending
      await tester.tap(find.text(l10n.prinShowSalaryShort));
      await tester.pumpAndSettle();
      expect(find.text(l10n.prinHideSalaryShort), findsOneWidget);
      await tester.tap(find.text(l10n.prinHideSalaryShort));
      await tester.pumpAndSettle();

      // Test HR, Kitchen, empty search filter, and Vice-Principal segments (menus, leaves, parents)
      for (final (isVp, pSeg, vpSeg, q) in [
        (false, PrincipalApprovalSegment.hr, VicePrincipalApprovalSegment.menus, ''),
        (false, PrincipalApprovalSegment.kitchen, VicePrincipalApprovalSegment.menus, ''),
        (false, PrincipalApprovalSegment.finance, VicePrincipalApprovalSegment.menus, '__NO_MATCH_QUERY__'),
        (true, PrincipalApprovalSegment.finance, VicePrincipalApprovalSegment.menus, ''),
        (true, PrincipalApprovalSegment.finance, VicePrincipalApprovalSegment.leaves, ''),
        (true, PrincipalApprovalSegment.finance, VicePrincipalApprovalSegment.parents, ''),
      ]) {
        final segState = fullState.copyWith(isVicePrincipal: isVp, principalSegment: pSeg, vpSegment: vpSeg);
        await tester.pumpWidget(
          _wrapApp(
            BlocProvider<PrincipalApprovalsBloc>.value(
              value: approvalsBloc,
              child: SingleChildScrollView(
                child: PrincipalApprovalsBody(
                  key: UniqueKey(),
                  isVicePrincipal: isVp,
                  currentUserId: 'user-prin-1',
                  currentEmployeeCode: 'HT-01',
                  state: segState,
                  busy: false,
                  query: q,
                  subFilter: 'all',
                  onClearSearch: () => clearedSearch++,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (q.isNotEmpty) {
          await tester.tap(find.text(l10n.prinClearFilters));
          await tester.pumpAndSettle();
        }
      }
      expect(clearedSearch, 1);
      await _cleanupWidgetTest(tester);
    });

    testWidgets(
      'PrincipalAlertsSheetContent & PrincipalApprovalsAndAlertsSection enforce VP finance redaction & 320dp',
      (tester) async {
        final alerts = PrincipalAlerts(
          date: '2026-12-09',
          teacherShortageCount: 1,
          missingTeacherTotal: 1,
          uncoveredShiftsCount: 1,
          totalAtSchool: 18,
          openSecurityIncidents: 1,
          emergencySecurityIncidents: 1,
          nearExpiryCount: 1,
          mealDiscrepanciesCount: 1,
          heldInspectionsCount: 1,
          pendingKitchenRequestsCount: 1,
          securityIncidents: [_seriousUnackedIncident],
          teacherShortages: const [
            TeacherShortageAlert(
              classroomId: 'cls-1',
              className: 'Lớp Mầm 1',
              requiredTeachers: 2,
              presentTeachers: 1,
              missingTeachers: 1,
            ),
          ],
          uncoveredDuties: const [
            UncoveredDutyAlert(shiftId: 'sh-1', shiftType: 'Ca đón sáng', employeeName: 'Cô Lan', time: '06:45-07:30'),
          ],
          heldInspections: const [
            KitchenHeldInspectionAlert(
              id: 'hi-1',
              mealType: 'lunch',
              mealDateKey: '2026-12-09',
              stage: 'pre_cook',
              inspectorName: 'YT Mai',
            ),
          ],
          menuWarnings: const [
            MenuAllergyWarningAlert(studentName: 'Bé Minh Khôi', dishName: 'Súp tôm', allergenMatched: 'Tôm'),
          ],
          mealDiscrepancies: const [
            KitchenDiscrepancyAlert(className: 'Lớp Mầm 1', message: 'Chênh 1 suất giữa giao và nhận'),
          ],
          nearExpiryItems: [
            KitchenNearExpiryAlert(
              ingredientName: 'Sữa tươi thanh trùng',
              status: 'near_expiry',
              quantity: 12,
              unit: 'hộp',
              expiryDate: DateTime.utc(2026, 12, 11),
            ),
          ],
          pendingKitchenRequests: const [
            KitchenPendingRequestAlert(
              id: 'kr-1',
              requestType: 'equipment_repair',
              title: 'Bảo trì tủ sấy bát',
              priority: 'high',
            ),
          ],
          pickupClasses: const [
            PickupClassAlert(
              classroomId: 'cls-1',
              className: 'Lớp Mầm 1',
              totalEnrolled: 25,
              notArrived: 0,
              atSchool: 18,
              pickedUp: 5,
              absent: 2,
            ),
          ],
          overdueItems: [
            OverdueAlertItem(
              id: 'ov-fin',
              type: 'payroll',
              typeLabel: 'Bảng lương',
              title: 'Phiếu lương tháng 11',
              daysOverdue: 6,
              dueDate: DateTime.utc(2026, 12, 3),
            ),
            OverdueAlertItem(
              id: 'ov-acad',
              type: 'leave',
              typeLabel: 'Đơn nghỉ phép',
              title: 'Đơn nghỉ Cô Ngọc Mai',
              daysOverdue: 3,
              createdAt: DateTime.utc(2026, 12, 6),
            ),
          ],
        );

        // 1. 320dp + 200% text scale check on PrincipalWriteRecoveryBanner & PrincipalApprovalsAndAlertsSection
        await _setViewport(tester, width: 320, height: 1800);
        await tester.pumpWidget(
          _wrapApp(
            textScale: 2.0,
            SingleChildScrollView(
              child: Column(
                children: [
                  PrincipalWriteRecoveryBanner(failure: const TimeoutFailure(), onReload: () {}),
                  PrincipalApprovalsAndAlertsSection(
                    isVicePrincipal: true,
                    workCounts: const PrincipalWorkCounts(
                      payroll: 3,
                      leave: 2,
                      refunds: 1,
                      operatingExpenses: 1,
                      profileChanges: 1,
                      parentFeedback: 2,
                    ),
                    alerts: alerts,
                    alertsFailure: const NetworkFailure(),
                    onRetry: () {},
                    onOpenApprovals: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Phiếu lương tháng 11'), findsNothing);
        expect(find.textContaining('Đơn nghỉ Cô Ngọc Mai'), findsOneWidget);

        // 2. PrincipalAlertsSheetContent filter chips (VP mode hides finance overdue, filters categories & severities)
        await _setViewport(tester, width: 960, height: 1800);
        await tester.pumpWidget(
          _wrapApp(
            PrincipalAlertsSheetContent(
              isVicePrincipal: true,
              alerts: alerts,
              alertsFailure: const TimeoutFailure(),
              onRetry: () {},
              onOpenApprovals: () {},
              onOpenAttendance: () {},
              onOpenHr: () {},
              onOpenKitchen: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Phiếu lương tháng 11'), findsNothing);
        expect(find.textContaining('Sữa tươi thanh trùng'), findsOneWidget);

        final l10n = AppLocalizations.of(tester.element(find.byType(PrincipalAlertsSheetContent)));
        // Filter pickup + critical -> yields empty filter state -> clear filters
        await tester.tap(find.text(l10n.prinFilterPickup));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.prinPriorityUrgent).first);
        await tester.pumpAndSettle();
        expect(find.text(l10n.prinNoMatchingAlertsTitle), findsOneWidget);
        await tester.tap(find.text(l10n.prinClearFilters));
        await tester.pumpAndSettle();

        await _cleanupWidgetTest(tester);
      },
    );
  });

  group('Module Drilldown Sheets (Kitchen, HR, Attendance, Finance) & Incident Detail Sheet', () {
    testWidgets('exercises Kitchen, HR, Attendance & Finance read-only drilldowns + VP finance block', (tester) async {
      await _setViewport(tester, width: 640, height: 1800);

      final opsRepo = _MockPrincipalOpsRepo();
      final drillRepo = _MockPrincipalDrilldownRepo();

      when(() => opsRepo.getDailyServings(any())).thenAnswer(
        (_) async => const Result.success(
          DailyServingsReport(
            dateKey: '2026-12-09',
            totalEnrolled: 50,
            totalPresent: 45,
            totalAbsent: 4,
            totalUnmarked: 1,
            totalRecommendedServings: 46,
            classBreakdown: [
              ClassServingPlan(
                className: 'Lớp Mầm 1',
                enrolled: 25,
                present: 22,
                recommendedServings: 22,
                attendanceComplete: true,
              ),
            ],
          ),
        ),
      );
      when(() => drillRepo.getMealServingOperations(date: any(named: 'date')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => drillRepo.getKitchenReconciliation(date: any(named: 'date'))).thenAnswer(
        (_) async => const Result.success(
          KitchenReconciliationReport(
            dateKey: '2026-12-09',
            plannedTotal: 45,
            cookedTotal: 45,
            deliveredTotal: 44,
            receivedTotal: 44,
            hasVariance: true,
            isClosed: false,
            blockers: ['Lớp Mầm 1 chưa xác nhận đủ 1 suất chiều'],
            rows: [
              KitchenReconciliationRow(
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                planned: 22,
                unmarked: 0,
                cooked: 22,
                delivered: 21,
                received: 21,
              ),
            ],
            safety: [KitchenSafetyStatusItem(mealType: 'lunch', dishes: 4, ready: true, allergyConflicts: 0)],
          ),
        ),
      );
      when(drillRepo.getInventoryAlerts).thenAnswer(
        (_) async => Result.success(
          InventoryAlertsReport(
            expiredItems: [
              InventoryExpiryAlertItem(
                id: 'ex-1',
                ingredientName: 'Phô mai lát',
                quantity: 2,
                unit: 'gói',
                expiryDate: DateTime.utc(2026, 12, 1),
              ),
            ],
            expiringItems: [
              InventoryExpiryAlertItem(
                id: 'ex-2',
                ingredientName: 'Sữa chua uống',
                quantity: 15,
                unit: 'lốc',
                expiryDate: DateTime.utc(2026, 12, 11),
              ),
            ],
            lowStockAlerts: const [
              InventoryLowStockItem(
                ingredientId: 'ing-1',
                name: 'Gạo ST25',
                unit: 'kg',
                currentStock: 8,
                minStockAlert: 20,
              ),
            ],
          ),
        ),
      );
      when(() => drillRepo.getHrStaffingSnapshot(date: any(named: 'date'))).thenAnswer(
        (_) async => const Result.success(
          HrStaffingSnapshot(
            date: '2026-12-09',
            totalClassrooms: 2,
            missingTeacherTotal: 1,
            uncoveredShiftsCount: 1,
            activeReplacementsCount: 1,
            classrooms: [
              StaffingClassroomItem(
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                requiredTeachers: 2,
                presentTeachers: 1,
                missingTeachers: 1,
              ),
            ],
            teacherShortages: [
              TeacherShortageAlert(
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                requiredTeachers: 2,
                presentTeachers: 1,
                missingTeachers: 1,
              ),
            ],
            uncoveredDuties: [
              UncoveredDutyAlert(shiftId: 's-1', shiftType: 'Ca trưa', employeeName: 'Cô Hà', time: '11:30-13:30'),
            ],
            replacements: [
              StaffReplacementSummary(
                id: 'rep-1',
                absentEmployeeName: 'Cô Mai',
                replacementEmployeeName: 'Cô Ánh',
                className: 'Lớp Mầm 1',
                shiftName: 'Ca sáng',
              ),
            ],
          ),
        ),
      );
      when(() => drillRepo.getDailyTimekeeping(date: any(named: 'date'))).thenAnswer(
        (_) async => Result.success(
          DailyTimekeepingSummary(
            date: '2026-12-09',
            rows: [
              const DailyTimekeepingRow(
                employeeId: 'e-1',
                employeeName: 'Cô Thu Lan',
                employeeCode: 'GV-01',
                role: 'teacher',
                shiftTime: '07:00-16:30',
              ),
              DailyTimekeepingRow(
                employeeId: 'e-2',
                employeeName: 'Cô Minh Ánh',
                employeeCode: 'GV-02',
                role: 'teacher',
                shiftTime: '07:00-16:30',
                checkInTime: DateTime.utc(2026, 12, 9, 0, 20),
                isLate: true,
                lateMinutes: 20,
              ),
              const DailyTimekeepingRow(
                employeeId: 'e-3',
                employeeName: 'Cô Ngọc Mai',
                employeeCode: 'GV-05',
                role: 'teacher',
                recordStatus: 'on_leave',
              ),
            ],
          ),
        ),
      );
      when(
        () => drillRepo.getClassAttendanceReport(
          classroomId: any(named: 'classroomId'),
          date: any(named: 'date'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          ClassAttendanceReport(
            classroomId: 'cls-1',
            className: 'Lớp Mầm 1',
            totalStudents: 25,
            present: 21,
            absent: 1,
            late: 1,
            absentPermission: 2,
            details: [
              ClassAttendanceStudentRow(
                studentId: 'stu-1',
                studentName: 'Bé Trần Minh Khôi',
                status: 'late',
                checkInTime: DateTime.utc(2026, 12, 9, 1, 15),
                note: 'Kẹt xe đầu ngõ',
              ),
              const ClassAttendanceStudentRow(
                studentId: 'stu-2',
                studentName: 'Bé Nguyễn Gia Bảo',
                status: 'absent_permission',
                note: 'Nghỉ khám răng',
              ),
            ],
          ),
        ),
      );
      when(() => opsRepo.getAccountingSummary(any())).thenAnswer(
        (_) async => const Result.success(
          AccountingSummaryReport(
            month: '2026-12',
            period: '12-2026',
            invoiceCount: 50,
            billed: 180000000,
            paidToDate: 150000000,
            remaining: 30000000,
            overdue: 4500000,
            payrollCount: 18,
            payrollTotalNet: 165000000,
            tuitionIncome: 150000000,
            payrollOutflow: 165000000,
            operatingOutflow: 12000000,
            purchaseOutflow: 18000000,
            refundOutflow: 350000,
            recordedNet: -45350000,
            byClass: [
              ClassFinanceBreakdown(
                className: 'Lớp Mầm 1',
                invoices: 25,
                billed: 90000000,
                paidToDate: 75000000,
                remaining: 15000000,
              ),
            ],
          ),
        ),
      );
      when(() => drillRepo.getFinanceDebts(period: any(named: 'period'))).thenAnswer(
        (_) async => Result.success(
          FinanceDebtsReport(
            totalInvoices: 2,
            totalDebt: 5600000,
            overdueDebt: 2600000,
            items: [
              FinanceDebtItem(
                id: 'fd-1',
                studentName: 'Bé Trần Minh Khôi',
                className: 'Lớp Mầm 1',
                period: '12-2026',
                totalAmount: 4600000,
                paidAmount: 2000000,
                remainingAmount: 2600000,
                status: 'partial',
                overdue: true,
                dueDate: DateTime.utc(2026, 12, 5),
              ),
            ],
          ),
        ),
      );

      final drillBloc = PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drillRepo);

      // Verify Vice-Principal finance drilldown guard at BLoC level too
      drillBloc.add(const FinanceDrilldownLoaded(month: '2026-12', isVicePrincipal: true));
      await tester.pump();
      expect(drillBloc.state.failure, isA<ForbiddenFailure>());

      late BuildContext hostCtx;
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) {
              hostCtx = ctx;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Kitchen drilldown sheet
      unawaited(
        showPrincipalKitchenDrilldownSheet(
          hostCtx,
          date: '2026-12-09',
          initialSummary: _sampleSummary,
          bloc: drillBloc,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Phô mai lát'), findsOneWidget);
      expect(find.textContaining('Gạo ST25'), findsOneWidget);
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      // 2. HR drilldown sheet
      unawaited(showPrincipalHrDrilldownSheet(hostCtx, date: '2026-12-09', bloc: drillBloc));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cô Thu Lan'), findsOneWidget);
      expect(find.textContaining('Cô Ánh'), findsOneWidget);
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      // 3. Attendance drilldown sheet -> drill into Lớp Mầm 1 -> back
      unawaited(showPrincipalAttendanceDrilldownSheet(hostCtx, initialSummary: _sampleSummary, bloc: drillBloc));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lớp Mầm 1'));
      await tester.pumpAndSettle();
      expect(find.text('Bé Trần Minh Khôi'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      // 4. Finance drilldown sheet: VP no-op vs Principal full render
      await showPrincipalFinanceDrilldownSheet(hostCtx, isVicePrincipal: true, month: '2026-12', bloc: drillBloc);
      await tester.pumpAndSettle();
      expect(find.text('Bé Trần Minh Khôi'), findsNothing);

      unawaited(showPrincipalFinanceDrilldownSheet(hostCtx, isVicePrincipal: false, month: '2026-12', bloc: drillBloc));
      await tester.pumpAndSettle();
      expect(find.textContaining('Bé Trần Minh Khôi'), findsOneWidget);
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      await _cleanupWidgetTest(tester, [drillBloc]);
    });

    testWidgets('showPrincipalIncidentDetailSheet enforces acknowledge-before-close & adds instruction', (
      tester,
    ) async {
      await _setViewport(tester, width: 640, height: 1500);

      final opsRepo = _MockPrincipalOpsRepo();
      final drillRepo = _MockPrincipalDrilldownRepo();

      final ackedIncident = SecurityIncidentItem(
        id: 'inc-serious',
        incidentDate: '2026-12-09',
        category: 'invalid_picker',
        severity: 'emergency',
        location: 'Cổng chính A',
        description: 'Người đến đón không có trong danh sách ủy quyền',
        status: 'in_progress',
        reportedByName: 'BV Quốc Tuấn',
        acknowledgedAt: DateTime.utc(2026, 12, 9, 10, 0),
        acknowledgedByName: 'HT Nguyễn Lan',
      );
      final closedIncident = SecurityIncidentItem(
        id: 'inc-serious',
        incidentDate: '2026-12-09',
        category: 'invalid_picker',
        severity: 'emergency',
        location: 'Cổng chính A',
        description: 'Người đến đón không có trong danh sách ủy quyền',
        status: 'closed',
        reportedByName: 'BV Quốc Tuấn',
        acknowledgedAt: DateTime.utc(2026, 12, 9, 10, 0),
        acknowledgedByName: 'HT Nguyễn Lan',
        resolvedAt: DateTime.utc(2026, 12, 9, 10, 15),
        resolvedByName: 'HT Nguyễn Lan',
        resolutionNote: 'Phụ huynh chính chủ đã đón bé an toàn',
      );

      when(() => opsRepo.acknowledgeIncident(any())).thenAnswer((_) async => const Result.success('Đã tiếp nhận'));
      when(opsRepo.getSecurityIncidents).thenAnswer((_) async => Result.success([ackedIncident]));
      when(
        () => drillRepo.addIncidentInstruction(
          id: any(named: 'id'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => Result.success(ackedIncident));
      when(
        () => opsRepo.closeIncident(
          id: any(named: 'id'),
          resolutionNote: any(named: 'resolutionNote'),
        ),
      ).thenAnswer((_) async => const Result.success('Đã đóng sự cố'));

      final incBloc = PrincipalIncidentDetailBloc(
        initialIncident: _seriousUnackedIncident,
        opsRepository: opsRepo,
        drilldownRepository: drillRepo,
      );

      late BuildContext hostCtx;
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) {
              hostCtx = ctx;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(hostCtx);

      unawaited(showPrincipalIncidentDetailSheet(hostCtx, incident: _seriousUnackedIncident, bloc: incBloc));
      await tester.pumpAndSettle();

      // Acknowledge first (enables Close button!)
      await tester.tap(find.text(l10n.prinAcknowledgeAlertBtn));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      verify(() => opsRepo.acknowledgeIncident('inc-serious')).called(1);

      // Add management instruction
      await tester.tap(find.text(l10n.prinAddInstructionTitle));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Giữ nguyên camera cổng A để lưu hồ sơ');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.prinSaveInstructionBtn));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Close incident
      when(opsRepo.getSecurityIncidents).thenAnswer((_) async => Result.success([closedIncident]));
      await tester.tap(find.text(l10n.prinCloseIncidentBtn));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Phụ huynh chính chủ đã đón bé an toàn');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.prinConfirmClose));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(incBloc.state.didMutate, isTrue);
      expect(incBloc.state.incident.status, 'closed');

      await _cleanupWidgetTest(tester, [incBloc]);
    });
  });

  group('PrincipalApprovalLabels, Events, States & Domain Entities exhaustive invariants', () {
    test('covers all PrincipalApprovalLabels mappings, TenantModules gating & Equatable props', () {
      for (final v in ['annual', 'sick', 'unpaid', 'maternity', 'personal', 'compensatory', 'other']) {
        expect(PrincipalApprovalLabels.staffLeaveType(v), isNotEmpty);
      }
      for (final v in ['utilities', 'rent', 'maintenance', 'supplies', 'marketing', 'services', 'equipment', 'x']) {
        expect(PrincipalApprovalLabels.operatingExpenseCategory(v), isNotEmpty);
      }
      for (final v in [
        'food',
        'ingredients',
        'equipment',
        'supplies',
        'cleaning',
        'stationery',
        'toy',
        'furniture',
        'it',
        'other',
        'x',
      ]) {
        expect(PrincipalApprovalLabels.procurementCategory(v), isNotEmpty);
      }
      for (final v in [
        'ingredient_purchase',
        'equipment_repair',
        'equipment_new',
        'special_diet',
        'cleaning_supplies',
        'x',
      ]) {
        expect(PrincipalApprovalLabels.kitchenRequestType(v), isNotEmpty);
      }
      for (final v in [
        'unauthorized_person',
        'invalid_picker',
        'child_safety',
        'accident',
        'lost_property',
        'equipment',
        'fire',
        'traffic',
        'other',
        'x',
      ]) {
        expect(PrincipalApprovalLabels.securityIncidentCategory(v), isNotEmpty);
      }
      for (final v in ['open', 'in_progress', 'handed_over', 'closed', 'x']) {
        expect(PrincipalApprovalLabels.securityIncidentStatus(v).$1, isNotEmpty);
      }
      for (final v in ['draft', 'reviewed', 'confirmed', 'paid', 'x']) {
        expect(PrincipalApprovalLabels.payrollStatus(v), isNotEmpty);
      }
      for (final v in [
        'MISSING_CHECK_IN',
        'MISSING_CHECK_OUT',
        'LATE_CHECK_IN',
        'EARLY_CHECK_OUT',
        'MANUAL_ADJUSTMENT',
        'OTHER',
      ]) {
        expect(PrincipalApprovalLabels.adjustmentType(v), isNotEmpty);
      }
      for (final v in ['critical', 'urgent', 'high', 'low', 'normal']) {
        expect(PrincipalApprovalLabels.priorityBadge(v).$1, isNotEmpty);
      }
      for (final v in ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday', 'funday']) {
        expect(PrincipalApprovalLabels.dayOfWeek(v), isNotEmpty);
      }
      for (final v in ['breakfast', 'morning_snack', 'lunch', 'afternoon_snack', 'supper']) {
        expect(PrincipalApprovalLabels.mealType(v), isNotEmpty);
      }
      for (final v in [
        'principal',
        'vice_principal',
        'teacher',
        'chef',
        'accountant',
        'hr',
        'guard',
        'admin',
        'system',
        'guest',
      ]) {
        expect(PrincipalApprovalLabels.roleLabel(v), isNotEmpty);
      }
      for (final v in [
        'leave',
        'payroll',
        'timekeeping',
        'employee',
        'contract',
        'shift',
        'security',
        'announcement',
        'system',
        '',
        'custom',
      ]) {
        expect(PrincipalApprovalLabels.auditCategory(v), isNotEmpty);
      }
      for (final v in ['', 'system', 'mobile', 'web', 'api', 'cron', 'device', 'cli']) {
        expect(PrincipalApprovalLabels.auditSource(v), isNotEmpty);
      }
      for (final v in ['payroll', 'leave', 'expense', 'refund', 'profile', 'recruitment', 'other']) {
        expect(PrincipalApprovalLabels.decisionType(v), isNotEmpty);
      }
      for (final v in [
        'fullName',
        'birthDate',
        'gender',
        'address',
        'allergies',
        'disease',
        'bloodType',
        'parentName',
        'parentPhone',
        'emergencyContact',
        'authorizedPickups',
        'nickname',
      ]) {
        expect(PrincipalApprovalLabels.profileField(v), isNotEmpty);
      }
      for (final v in ['finance', 'attendance', 'academic', 'student', 'hr', 'class', 'custom']) {
        expect(PrincipalApprovalLabels.reportType(v), isNotEmpty);
      }
      for (final v in ['directive', 'meeting', 'shift', 'general']) {
        expect(PrincipalApprovalLabels.directiveCategory(v), isNotEmpty);
      }
      for (final v in ['present', 'late', 'absent_permission', 'absent', 'unmarked']) {
        expect(PrincipalApprovalLabels.attendanceStatus(v).$1, isNotEmpty);
      }

      // Module gating & self-approval helpers
      const gatedState = PrincipalApprovalsState(
        isVicePrincipal: true,
        moduleGateConfigured: true,
        enabledModules: {TenantModules.nutrition},
      );
      expect(gatedState.allowedVpSegments, [VicePrincipalApprovalSegment.menus]);
      expect(gatedState.hasNoEnabledSegments, isFalse);
      expect(_selfPayroll.isOwnPayroll(currentUserId: '', currentEmployeeCode: 'ht-01'), isTrue);

      // Events & entities props coverage
      expect(
        const ApprovalsStarted(
          isVicePrincipal: false,
          month: '2026-12',
          enabledModules: {TenantModules.finance},
          moduleGateConfigured: true,
        ).props,
        isNotEmpty,
      );
      expect(
        const ApprovalsModulesChanged(enabledModules: {TenantModules.hr}, moduleGateConfigured: true).props,
        isNotEmpty,
      );
      expect(const ApprovalsRefreshed().props, isEmpty);
      expect(const ApprovalsMonthChanged('2026-12').props, ['2026-12']);
      expect(const PrincipalSegmentChanged(PrincipalApprovalSegment.hr).props, [PrincipalApprovalSegment.hr]);
      expect(const VicePrincipalSegmentChanged(VicePrincipalApprovalSegment.leaves).props, isNotEmpty);
      expect(const PayrollConfirmed('p1').props, ['p1']);
      expect(const PayrollReopened(id: 'p1', reason: 'r').props, ['p1', 'r']);
      expect(const OperatingExpenseReviewed(id: 'e1', decision: 'approved').props, isNotEmpty);
      expect(const RefundRequestReviewed(id: 'r1', decision: 'rejected', reviewNote: 'n').props, isNotEmpty);
      expect(const AccountingPeriodToggled(close: true, reason: 'close month').props, isNotEmpty);
      expect(const StaffLeaveReviewed(id: 's1', approved: true).props, isNotEmpty);
      expect(const TimekeepingCorrectionReviewed(id: 'c1', version: 1, approved: false).props, isNotEmpty);
      expect(const MenuReviewed(id: 'm1', approved: true).props, isNotEmpty);
      expect(const KitchenRequestReviewed(id: 'k1', status: 'approved').props, isNotEmpty);
      expect(const ProcurementRequestReviewed(id: 'pr1', status: 'rejected').props, isNotEmpty);
      expect(const VpStudentLeaveReviewed(id: 'sl1', decision: 'approved').props, isNotEmpty);
      expect(const VpFeedbackResponded(id: 'fb1', response: 'ok').props, isNotEmpty);
      expect(const VpProfileChangeReviewed(id: 'pc1', decision: 'approved').props, isNotEmpty);

      expect(const OperationsStarted().props, isEmpty);
      expect(const OperationsRefreshed().props, isEmpty);
      expect(const OperationsSegmentChanged(PrincipalOpsSegment.security).props, [PrincipalOpsSegment.security]);
      expect(const OperationsStudentFilterChanged(classroomId: 'cls-1', search: 'Bảo').props, isNotEmpty);
      expect(
        const ClassroomCreated(name: 'Mầm 2', ageGroup: '3-4', maxSize: 25, schoolYear: '2026-2027').props,
        isNotEmpty,
      );
      expect(const HomeroomTeacherAssigned(classroomId: 'cls-1', teacherId: 'gv-1').props, isNotEmpty);
      expect(const StudentStatusChanged(studentId: 'stu-1', status: 'paused', reason: 'Bảo lưu').props, isNotEmpty);
      expect(
        const StudentTransferred(
          studentId: 'stu-1',
          toClassroomId: 'cls-2',
          reason: 'Chuyển khối',
          idempotencyKey: 'idem-tr',
        ).props,
        isNotEmpty,
      );
      expect(const SecurityIncidentAcknowledged('inc-1').props, ['inc-1']);

      expect(_sampleSummary.props, isNotEmpty);
      expect(_seriousUnackedIncident.props, isNotEmpty);
      expect(_activeEmergency.props, isNotEmpty);
      expect(
        const ExecutivePendingLeaveItem(id: 'l1', employeeName: 'GV', leaveType: 'sick', reason: 'Ốm').props,
        isNotEmpty,
      );
      expect(
        const ExecutiveAllergyStudentItem(
          studentId: 's1',
          studentName: 'Bé A',
          className: 'Mầm 1',
          allergens: ['Sữa'],
        ).props,
        isNotEmpty,
      );
      expect(
        const SavedReportDetail(
          summary: SavedReportSummary(
            id: 'r1',
            reportType: 'finance',
            period: 'monthly',
            periodValue: '12-2026',
            generatedByName: 'HT Lan',
            status: 'published',
          ),
          metrics: {'net': '55M'},
        ).props,
        isNotEmpty,
      );
      expect(
        const DirectiveReceiptsReport(
          announcementId: 'a1',
          title: 'Họp hội đồng',
          total: 10,
          readCount: 8,
          unreadCount: 2,
          readPercent: 80,
          recipients: [DirectiveRecipientReceipt(userId: 'u1', fullName: 'Cô Lan', role: 'teacher', isRead: true)],
        ).props,
        isNotEmpty,
      );
    });
  });
}
