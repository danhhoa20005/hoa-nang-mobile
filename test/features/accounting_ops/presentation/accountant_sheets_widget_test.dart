import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_detail_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_invoice_detail_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_pending_queue_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_quick_report_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_alerts_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_expense_detail_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_invoice_detail_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_pending_tx_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_quick_report_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_student_tuition_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_tx_detail_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_disburse_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/cashbook_views.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockInvoiceDetailBloc extends MockBloc<AccountantInvoiceDetailEvent, AccountantInvoiceDetailState>
    implements AccountantInvoiceDetailBloc {}

class _MockPendingQueueBloc extends MockBloc<AccountantPendingQueueEvent, AccountantPendingQueueState>
    implements AccountantPendingQueueBloc {}

class _MockQuickReportBloc extends MockBloc<AccountantQuickReportEvent, AccountantQuickReportState>
    implements AccountantQuickReportBloc {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: Scaffold(body: child),
  );
}

final _sampleInvoice = AccountantInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 300000,
  extraFee: 0,
  discount: 100000,
  totalAmount: 4500000,
  paidAmount: 2000000,
  status: 'partial',
  dueDate: DateTime.utc(2026, 12, 1),
  note: 'Đóng trước 01/12',
);

const _samplePayroll = PayrollRecord(
  id: 'pr-1',
  employeeId: 'e1',
  employeeCode: 'GV01',
  employeeName: 'Cô Hồng Nhung',
  departmentName: 'Khối Mầm',
  month: 12,
  year: 2026,
  baseSalary: 10000000,
  standardWorkDays: 26,
  actualWorkDays: 25,
  paidLeaveDays: 1,
  unpaidLeaveDays: 0,
  overtimeMinutes: 60,
  overtimePay: 150000,
  positionAllowance: 500000,
  lunchAllowance: 700000,
  otherAllowance: 0,
  insuranceDeduction: 1050000,
  advancePayment: 500000,
  otherDeduction: 0,
  insuranceConfirmed: true,
  insuranceBasisNote: 'HĐLĐ 2026 · BHXH 10.5%',
  deductionShortfall: 100000,
  grossSalary: 11350000,
  netSalary: 9800000,
  status: 'confirmed',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const AccountantInvoiceDetailLoaded('inv-1'));
    registerFallbackValue(const AccountantStudentTuitionLoaded('stu-1'));
    registerFallbackValue(const AccountantPendingQueueLoaded(AccountingMonth(year: 2026, month: 12)));
    registerFallbackValue(const AccountantQuickReportLoaded(AccountingMonth(year: 2026, month: 12)));
    registerFallbackValue(
      const AccountantPurchaseExpenseRecorded(
        RecordPurchaseExpenseInput(
          orderId: 'po-1',
          amount: 1000,
          paidAt: '2026-12-03',
          method: 'cash',
          documentNumber: 'PC-1',
        ),
      ),
    );
  });

  testWidgets('AC03 & AC04 hiển thị hồ sơ học phí trẻ (không có sức khỏe) và chi tiết hóa đơn (không nút hủy)', (
    tester,
  ) async {
    final detailBloc = _MockInvoiceDetailBloc();
    when(() => detailBloc.state).thenReturn(
      AccountantInvoiceDetailState(
        detailStatus: LoadStatus.success,
        adjustments: const [
          InvoiceAdjustmentRecord(
            id: 'adj-1',
            invoiceId: 'inv-1',
            type: 'discount',
            amount: 100000,
            reason: 'Miễn giảm anh chị em',
            recordedByName: 'KT Lan',
          ),
        ],
        payments: const [
          InvoicePaymentRecord(
            id: 'pay-1',
            invoiceId: 'inv-1',
            receiptNumber: 'PT-001',
            amount: 2000000,
            method: 'cash',
          ),
        ],
        studentStatus: LoadStatus.success,
        studentInvoices: [_sampleInvoice],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => Column(
            children: [
              ElevatedButton(
                onPressed: () => showAccountantInvoiceDetailSheet(
                  ctx,
                  invoice: _sampleInvoice,
                  isPeriodClosed: false,
                  onCollect: () {},
                  onAdjust: () {},
                  onOpenReceipt: (_) {},
                  detailBloc: detailBloc,
                ),
                child: const Text('Mở AC04'),
              ),
              ElevatedButton(
                onPressed: () => showAccountantStudentTuitionSheet(
                  ctx,
                  studentId: 'stu-1',
                  studentName: 'Bé Gia Hân',
                  className: 'Lớp Mầm 1',
                  bloc: detailBloc,
                ),
                child: const Text('Mở AC03'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở AC04'));
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ học phí bé'), findsOneWidget);
    expect(find.textContaining('Miễn giảm anh chị em'), findsOneWidget);
    expect(find.text('PT-001'), findsOneWidget);
    expect(find.text('Thu học phí'), findsOneWidget);
    expect(find.text('Điều chỉnh khoản phí'), findsOneWidget);
    expect(find.textContaining('Hủy hóa đơn'), findsNothing);

    Navigator.of(tester.element(find.text('Hồ sơ học phí bé'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở AC03'));
    await tester.pumpAndSettle();
    expect(find.text('Tổng hợp đa kỳ (1 hóa đơn)'), findsOneWidget);
    expect(find.textContaining('Dị ứng'), findsNothing);
    expect(find.textContaining('Chiều cao'), findsNothing);
  });

  testWidgets('AC06 hardened disburse sheet ghim 1 Idempotency-Key cố định qua lần retry & dùng LucianSlideConfirm', (
    tester,
  ) async {
    final expBloc = _MockExpensesBloc();
    final stateCtrl = StreamController<AccountantExpensesState>.broadcast();
    when(() => expBloc.stream).thenAnswer((_) => stateCtrl.stream);
    when(() => expBloc.state).thenReturn(AccountantExpensesState(status: LoadStatus.success));
    final sentKeys = <String?>[];
    when(() => expBloc.add(any())).thenAnswer((inv) {
      final ev = inv.positionalArguments.first;
      if (ev is AccountantPurchaseExpenseRecorded) sentKeys.add(ev.input.idempotencyKey);
    });

    const order = ExpenseOrderItem(
      id: 'po-1',
      orderCode: 'PO-001',
      supplierName: 'Thực phẩm Sạch',
      totalAmount: 5000000,
      paidAmount: 2000000,
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => showHardenedPurchaseExpenseSheet(ctx, order: order, bloc: expBloc),
            child: const Text('Mở Chi mua sắm'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở Chi mua sắm'));
    await tester.pumpAndSettle();

    expect(find.byType(LucianSlideConfirm), findsOneWidget);
    // Chọn Tiền mặt để chỉ cần điền số chứng từ
    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Số chứng từ chi *'), 'PC-100');
    await tester.pumpAndSettle();

    final thumb = find.byIcon(Icons.double_arrow_rounded);
    await tester.ensureVisible(thumb);
    await tester.pumpAndSettle();
    await tester.drag(thumb, const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(sentKeys, hasLength(1));
    expect(sentKeys.first, isNotEmpty);

    // Giả lập lỗi máy chủ → modal giữ mở và reset slider, retry dùng CÙNG Idempotency-Key!
    stateCtrl.add(
      AccountantExpensesState(
        status: LoadStatus.success,
        submitStatus: SubmitStatus.failure,
        submitFailure: const ServerFailure(message: 'Lỗi tạm thời máy chủ'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Lỗi tạm thời máy chủ'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.double_arrow_rounded));
    await tester.pumpAndSettle();
    await tester.drag(find.byIcon(Icons.double_arrow_rounded), const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(sentKeys, hasLength(2));
    expect(sentKeys[1], equals(sentKeys[0]));

    await stateCtrl.close();
  });

  testWidgets('AC08 chi tiết chi mua sắm, chi vận hành và phiếu lương (tôn trọng PrivacyMask, không nút duyệt HT)', (
    tester,
  ) async {
    const purchase = PurchaseExpenseRecord(
      id: 'pe-1',
      orderId: 'po-1',
      orderCode: 'PO-001',
      supplierName: 'Thực phẩm Sạch',
      amount: 3000000,
      method: 'bank_transfer',
      documentNumber: 'PC-01',
      transactionRef: 'FT-9988',
      recordedByName: 'KT Lan',
    );
    const operating = OperatingExpenseRecord(
      id: 'oe-1',
      category: 'utilities',
      payee: 'EVN HCM',
      description: 'Tiền điện tháng 12',
      amount: 2500000,
      method: 'bank_transfer',
      documentNumber: 'PC-VH-01',
      approvalReference: 'DUYET-12',
      recordedByName: 'KT Lan',
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => Column(
            children: [
              ElevatedButton(
                onPressed: () => showAccountantPurchaseExpenseDetailSheet(ctx, record: purchase),
                child: const Text('Mở Purchase'),
              ),
              ElevatedButton(
                onPressed: () => showAccountantOperatingExpenseDetailSheet(ctx, record: operating),
                child: const Text('Mở Operating'),
              ),
              ElevatedButton(
                onPressed: () => showAccountantPayrollDetailSheet(
                  ctx,
                  record: _samplePayroll,
                  salaryRevealed: false,
                  isPeriodClosed: false,
                  onMarkPaid: () {},
                ),
                child: const Text('Mở Payroll'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở Purchase'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết chi mua sắm'), findsOneWidget);
    expect(find.text('FT-9988'), findsOneWidget);
    Navigator.of(tester.element(find.text('Chi tiết chi mua sắm'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở Operating'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết chi vận hành'), findsOneWidget);
    expect(find.text('DUYET-12'), findsOneWidget);
    Navigator.of(tester.element(find.text('Chi tiết chi vận hành'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở Payroll'));
    await tester.pumpAndSettle();
    expect(find.text('***.***.*** ₫'), findsWidgets);
    expect(find.text('HĐLĐ 2026 · BHXH 10.5%'), findsOneWidget);
    expect(find.text('Xác nhận chi lương'), findsOneWidget);
    expect(find.text('Xác nhận bảng lương'), findsNothing);
  });

  testWidgets('AC05, AC06, AC09 (>10 ngày & lịch sử đối soát), AC10, AC11 và AC12 hiển thị đầy đủ', (tester) async {
    final queueBloc = _MockPendingQueueBloc();
    const tx = AccountantTransactionItem(
      id: 'tx-1',
      kind: AccountantTxKind.cashbookEntry,
      title: 'Bút toán sổ quỹ cần rà chứng từ',
      counterparty: 'Bé An · Mầm 1',
      amount: 1500000,
      statusCode: 'needs_review',
      documentNumber: 'PT-11',
      issueWarning: 'Thiếu mã giao dịch',
      isInflow: true,
    );
    when(() => queueBloc.state).thenReturn(
      AccountantPendingQueueState(
        month: const AccountingMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        transactions: const [tx],
        alerts: const [
          FinancialAlertItem(
            id: 'a1',
            severity: FinancialAlertSeverity.high,
            category: 'Công nợ học phí',
            title: 'Có khoản học phí quá hạn thanh toán',
            detail: 'Cần rà soát và nhắc đóng học phí.',
            target: FinancialAlertTarget.tuition,
            metricText: '2.000.000 ₫',
          ),
        ],
        lastUpdated: DateTime.utc(2026, 12, 3, 4),
      ),
    );

    final reportBloc = _MockQuickReportBloc();
    when(() => reportBloc.state).thenReturn(
      AccountantQuickReportState(
        month: const AccountingMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        comparisons: const [
          MonthlyComparisonEntry(
            month: AccountingMonth(year: 2026, month: 12),
            failure: NetworkFailure(message: 'Tạm mất kết nối'),
          ),
        ],
        savedReports: const [
          SavedPeriodicReport(
            id: 'r-1',
            reportType: 'finance',
            period: 'monthly',
            periodValue: '12-2026',
            generatedByName: 'KT Lan',
            status: 'draft',
          ),
        ],
        lastUpdated: DateTime.utc(2026, 12, 3, 4),
      ),
    );

    // Kiểm tra AC09 hiển thị đủ 12 ngày (không cắt .take(10)) + nút Lịch sử (2) + AC11 period history
    final twelveDays = List.generate(
      12,
      (i) => CashbookDaySummary(
        workDate: '2026-12-${(i + 1).toString().padLeft(2, '0')}',
        totals: const CashMethodTotals(
          cashIn: 100000,
          cashOut: 0,
          bankIn: 0,
          bankOut: 0,
          walletIn: 0,
          walletOut: 0,
          count: 1,
        ),
        reconciliation: i == 0
            ? const DailyReconciliationInfo(
                id: 'rec-1',
                actual: CashMethodTotals.empty,
                bookSnapshot: CashMethodTotals.empty,
                evidenceReference: 'SK-01',
                revision: 2,
                recordedByName: 'KT Lan',
                status: 'matched',
                history: [
                  DailyReconciliationHistoryEntry(
                    revision: 1,
                    actual: CashMethodTotals.empty,
                    bookSnapshot: CashMethodTotals.empty,
                    evidenceReference: 'SK-01',
                    changedByName: 'KT Lan',
                  ),
                  DailyReconciliationHistoryEntry(
                    revision: 2,
                    actual: CashMethodTotals.empty,
                    bookSnapshot: CashMethodTotals.empty,
                    evidenceReference: 'SK-02',
                    changedByName: 'KT Lan',
                    changeReason: 'Đối chiếu lại',
                  ),
                ],
              )
            : null,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        SingleChildScrollView(
          child: Column(
            children: [
              CashbookLedgerView(
                state: AccountantCashbookState(
                  month: const AccountingMonth(year: 2026, month: 12),
                  status: LoadStatus.success,
                  cashbook: CashbookSnapshot(
                    entries: const [],
                    daily: twelveDays,
                    overall: CashMethodTotals.empty,
                    totalEntries: 25,
                    page: 1,
                    totalPages: 2,
                  ),
                  cashbookPage: 1,
                  cashbookTotalPages: 2,
                ),
                onReconcileDay: (_) {},
              ),
              const PayrollAuditTrailView(
                logs: [],
                periodInfo: AccountingPeriodInfo(
                  month: '2026-12',
                  status: 'closed',
                  revision: 1,
                  history: [
                    PeriodHistoryItem(action: 'close', actorName: 'Hiệu trưởng', revision: 1, reason: 'Chốt sổ'),
                  ],
                ),
              ),
              Builder(
                builder: (ctx) => Wrap(
                  children: [
                    ElevatedButton(
                      onPressed: () => showAccountantPendingTransactionsSheet(
                        ctx,
                        month: const AccountingMonth(year: 2026, month: 12),
                        bloc: queueBloc,
                      ),
                      child: const Text('AC05'),
                    ),
                    ElevatedButton(
                      onPressed: () => showAccountantTransactionDetailSheet(ctx, item: tx, isPeriodClosed: false),
                      child: const Text('AC06'),
                    ),
                    ElevatedButton(
                      onPressed: () => showAccountantFinancialAlertsSheet(
                        ctx,
                        month: const AccountingMonth(year: 2026, month: 12),
                        bloc: queueBloc,
                      ),
                      child: const Text('AC10'),
                    ),
                    ElevatedButton(
                      onPressed: () => showAccountantQuickReportSheet(
                        ctx,
                        month: const AccountingMonth(year: 2026, month: 12),
                        bloc: reportBloc,
                      ),
                      child: const Text('AC12'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đối soát quỹ cuối ngày (12 ngày)'), findsOneWidget);
    expect(find.text('Lịch sử chốt / mở kỳ kế toán (1)'), findsOneWidget);
    expect(find.textContaining('Nhật ký kiểm toán tài chính toàn trường nằm trên bản Web'), findsOneWidget);

    await tester.ensureVisible(find.text('AC05'));
    await tester.tap(find.text('AC05'));
    await tester.pumpAndSettle();
    expect(find.text('Giao dịch cần xử lý'), findsOneWidget);
    expect(find.textContaining('Không tự động đối chiếu ngân hàng'), findsOneWidget);
    Navigator.of(tester.element(find.text('Giao dịch cần xử lý'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('AC06'));
    await tester.pumpAndSettle();
    expect(find.text('Cảnh báo chứng từ / đối soát'), findsOneWidget);
    expect(find.text('PT-11'), findsOneWidget);
    Navigator.of(tester.element(find.text('Cảnh báo chứng từ / đối soát'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('AC10'));
    await tester.pumpAndSettle();
    expect(find.text('Cảnh báo tài chính'), findsOneWidget);
    expect(find.text('Có khoản học phí quá hạn thanh toán'), findsOneWidget);
    Navigator.of(tester.element(find.text('Cảnh báo tài chính'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('AC12'));
    await tester.pumpAndSettle();
    expect(find.text('Báo cáo nhanh'), findsOneWidget);
    expect(find.text('Chưa tải được'), findsOneWidget);
    expect(find.textContaining('Xuất Excel'), findsOneWidget);
    expect(find.textContaining('Cập nhật lúc'), findsOneWidget);
  });
}
