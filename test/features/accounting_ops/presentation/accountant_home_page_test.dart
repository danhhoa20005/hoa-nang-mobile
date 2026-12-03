import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_home_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/payroll_tab.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockOverviewBloc extends MockBloc<AccountantOverviewEvent, AccountantOverviewState>
    implements AccountantOverviewBloc {}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: child,
  );
}

void main() {
  late _MockOverviewBloc overviewBloc;

  setUpAll(() {
    registerFallbackValue(const AccountantOverviewStarted());
  });

  setUp(() async {
    await sl.reset();
    overviewBloc = _MockOverviewBloc();
    sl.registerFactory<AccountantOverviewBloc>(() => overviewBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets('AccountantHomePage hiển thị 4 KPI, tỷ lệ thu theo lớp, mua sắm và cảnh báo kỳ đã khóa', (tester) async {
    const month = AccountingMonth(year: 2026, month: 12);
    when(() => overviewBloc.state).thenReturn(
      AccountantOverviewState(
        month: month,
        status: LoadStatus.success,
        periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'closed', revision: 1),
        financeReport: const FinanceReportSummary(
          period: '12-2026',
          totalInvoices: 20,
          totalAmount: 80000000,
          totalPaid: 60000000,
          totalRemaining: 20000000,
          paidCount: 15,
          partialCount: 3,
          unpaidCount: 2,
          byClass: [
            ClassFinanceStat(
              classroomId: 'cls-1',
              className: 'Lớp Mầm 1',
              totalStudents: 20,
              totalAmount: 80000000,
              paidAmount: 60000000,
              paidCount: 15,
            ),
          ],
        ),
        procurement: const ProcurementOverview(
          period: '12-2026',
          pendingEstimate: 5000000,
          orderedCommitment: 12000000,
          requestCount: 2,
          orderCount: 3,
        ),
        accountingSummary: const AccountingSummaryReport(
          month: '2026-12',
          period: '12-2026',
          billed: 80000000,
          paidToDate: 60000000,
          remaining: 20000000,
          overdue: 5000000,
          payrollCount: 10,
          payrollTotalNet: 95000000,
          tuitionIncome: 60000000,
          tuitionRefundOutflow: 0,
          purchaseOutflow: 8000000,
          operatingOutflow: 4000000,
          payrollOutflow: 95000000,
          recordedNet: -47000000,
        ),
        lastUpdated: DateTime.utc(2026, 12, 3, 4),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<AccountantOverviewBloc>.value(value: overviewBloc, child: const AccountantHomeView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tổng quan tài chính'), findsOneWidget);
    expect(find.text('Tháng 12/2026'), findsOneWidget);
    expect(find.text('Kỳ kế toán đã khóa'), findsNWidgets(2));
    expect(find.text('Tổng phải thu'), findsOneWidget);
    expect(find.text('Đã thu học phí'), findsOneWidget);
    expect(find.text('Công nợ còn lại'), findsOneWidget);
    expect(find.text('Tổng chi & Lương'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Lớp Mầm 1'), 250);
    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.textContaining('75%'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Nhiệm vụ Ban Giám hiệu'), 250);
    expect(find.text('Nhiệm vụ Ban Giám hiệu'), findsOneWidget);
  });

  testWidgets('PayrollTab che lương mặc định bằng PrivacyMask và KHÔNG hiển thị nút duyệt confirmed (Hiệu trưởng)', (
    tester,
  ) async {
    const reviewedPayroll = PayrollRecord(
      id: 'pr-rev',
      employeeId: 'e1',
      employeeCode: 'GV01',
      employeeName: 'Cô Hồng Nhung',
      month: 12,
      year: 2026,
      baseSalary: 10000000,
      standardWorkDays: 26,
      actualWorkDays: 26,
      paidLeaveDays: 0,
      unpaidLeaveDays: 0,
      overtimeMinutes: 0,
      overtimePay: 0,
      positionAllowance: 500000,
      lunchAllowance: 700000,
      otherAllowance: 0,
      insuranceDeduction: 1050000,
      advancePayment: 0,
      otherDeduction: 0,
      insuranceConfirmed: true,
      insuranceBasisNote: 'BHXH 10.5%',
      deductionShortfall: 0,
      grossSalary: 11200000,
      netSalary: 10150000,
      status: 'reviewed',
    );
    const confirmedPayroll = PayrollRecord(
      id: 'pr-conf',
      employeeId: 'e2',
      employeeCode: 'GV02',
      employeeName: 'Cô Lan Anh',
      month: 12,
      year: 2026,
      baseSalary: 10000000,
      standardWorkDays: 26,
      actualWorkDays: 26,
      paidLeaveDays: 0,
      unpaidLeaveDays: 0,
      overtimeMinutes: 0,
      overtimePay: 0,
      positionAllowance: 0,
      lunchAllowance: 700000,
      otherAllowance: 0,
      insuranceDeduction: 1050000,
      advancePayment: 0,
      otherDeduction: 0,
      insuranceConfirmed: true,
      insuranceBasisNote: 'BHXH 10.5%',
      deductionShortfall: 0,
      grossSalary: 10700000,
      netSalary: 9650000,
      status: 'confirmed',
    );

    final state = AccountantExpensesState(
      month: const AccountingMonth(year: 2026, month: 12),
      status: LoadStatus.success,
      salaryRevealed: false,
      periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'open'),
      payrollSummary: const PayrollMonthSummary(
        payrolls: [reviewedPayroll, confirmedPayroll],
        totalEmployees: 2,
        totalNet: 19800000,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(
            child: PayrollTab(
              state: state,
              onToggleReveal: () {},
              onAutoHide: () {},
              onAdjustPayroll: (_) {},
              onMarkReviewed: (_) {},
              onMarkPaid: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Lương được che mặc định
    expect(find.text('***.***.*** ₫'), findsWidgets);
    expect(find.text('Hiện lương'), findsOneWidget);
    // Phiếu reviewed chỉ chờ HT xác nhận, KHÔNG có nút xác nhận của Hiệu trưởng
    expect(find.text('Chờ HT xác nhận'), findsOneWidget);
    expect(find.text('Xác nhận bảng lương'), findsNothing);
    // Phiếu confirmed có nút chi lương của Kế toán
    expect(find.text('Xác nhận chi lương'), findsOneWidget);
  });
}
