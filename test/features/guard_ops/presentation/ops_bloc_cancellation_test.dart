import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_detail_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_detail_repository.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_invoice_detail_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_pending_queue_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_quick_report_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_log_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_quick_search_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_picker_photo_card.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_kitchen_history_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_widgets.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/domain/repositories/staff_tasks_repository.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockGuardRepo extends Mock implements GuardOpsRepository {}

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

class _MockAccountingDetailRepo extends Mock implements AccountingDetailRepository {}

class _MockKitchenRepo extends Mock implements KitchenOpsRepository {}

class _MockStaffTasksRepo extends Mock implements StaffTasksRepository {}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

Cancellation _captureCancel(Invocation inv, List<Cancellation> sink) {
  final c = inv.namedArguments[#cancellation] as Cancellation?;
  expect(c, isNotNull, reason: 'BLoC bắt buộc truyền Cancellation xuống repository');
  sink.add(c!);
  return c;
}

void main() {
  group('HN-031/032 — GuardOps 6 BLoCs hủy Cancellation khi reload và close()', () {
    late _MockGuardRepo repo;

    setUp(() {
      repo = _MockGuardRepo();
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardVisitor>[]));
      when(
        () => repo.getIncidents(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(<GuardIncident>[]));
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardSupplierDelivery>[]));
      when(
        () => repo.getExpectedOrders(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(<GuardExpectedOrder>[]));
      when(
        () => repo.getLiveScanEvents(
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardLiveScanEvent>[]));
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardPickupRecord>[]));
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardShiftHandover>[]));
      when(
        () => repo.getReceivers(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getGateEvents(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardGateEvent>[]));
      when(
        () => repo.searchGuardStudents(
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardStudentSummary>[]));
    });

    test(
      'GuardDashboardBloc, GuardGateLogBloc, GuardGatePickupBloc, GuardLogsBloc, GuardQuickSearchBloc, GuardSafetyBloc',
      () async {
        final dashTokens = <Cancellation>[];
        when(
          () => repo.getDashboard(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          _captureCancel(inv, dashTokens);
          return Completer<Result<GuardDashboardSummary>>().future;
        });
        final dashBloc = GuardDashboardBloc(repo)..add(const GuardDashboardLoaded(dateKey: '2026-12-03'));
        await _tick();
        dashBloc.add(const GuardDashboardLoaded(dateKey: '2026-12-04'));
        await _tick();
        expect(dashTokens, hasLength(2));
        expect(dashTokens[0].isCancelled, isTrue);
        expect(dashTokens[1].isCancelled, isFalse);
        await dashBloc.close();
        expect(dashTokens[1].isCancelled, isTrue);

        final logTokens = <Cancellation>[];
        when(
          () => repo.getGateEvents(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          _captureCancel(inv, logTokens);
          return Completer<Result<List<GuardGateEvent>>>().future;
        });
        final logBloc = GuardGateLogBloc(repo)..add(const GuardGateLogLoaded(dateKey: '2026-12-03'));
        await _tick();
        logBloc.add(const GuardGateLogLoaded(dateKey: '2026-12-04'));
        await _tick();
        expect(logTokens[0].isCancelled, isTrue);
        await logBloc.close();
        expect(logTokens[1].isCancelled, isTrue);

        final pickupTokens = <Cancellation>[];
        when(() => repo.getPickupClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          _captureCancel(inv, pickupTokens);
          return Completer<Result<List<GuardClassroom>>>().future;
        });
        final pickupBloc = GuardGatePickupBloc(repo)..add(const GuardGateStarted(dateKey: '2026-12-03'));
        await _tick();
        pickupBloc.add(const GuardGateStarted(dateKey: '2026-12-04'));
        await _tick();
        expect(pickupTokens[0].isCancelled, isTrue);
        await pickupBloc.close();
        expect(pickupTokens[1].isCancelled, isTrue);

        final logsTokens = <Cancellation>[];
        when(
          () => repo.getVisitors(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          _captureCancel(inv, logsTokens);
          return Completer<Result<List<GuardVisitor>>>().future;
        });
        final logsBloc = GuardLogsBloc(repo)..add(const GuardLogsLoaded(dateKey: '2026-12-03'));
        await _tick();
        logsBloc.add(const GuardLogsLoaded(dateKey: '2026-12-04'));
        await _tick();
        expect(logsTokens[0].isCancelled, isTrue);
        await logsBloc.close();
        expect(logsTokens[1].isCancelled, isTrue);

        final searchTokens = <Cancellation>[];
        when(
          () => repo.searchGuardStudents(
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          _captureCancel(inv, searchTokens);
          return Completer<Result<List<GuardStudentSummary>>>().future;
        });
        final searchBloc = GuardQuickSearchBloc(repo, searchDebounce: Duration.zero)
          ..add(const GuardQuickSearchQueryChanged('an'));
        await _tick();
        searchBloc.add(const GuardQuickSearchQueryChanged('anh'));
        await _tick();
        expect(searchTokens[0].isCancelled, isTrue);
        await searchBloc.close();
        expect(searchTokens[1].isCancelled, isTrue);

        final safetyTokens = <Cancellation>[];
        when(() => repo.getIncidents(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          _captureCancel(inv, safetyTokens);
          return Completer<Result<List<GuardIncident>>>().future;
        });
        final safetyBloc = GuardSafetyBloc(repo)..add(const GuardSafetyLoaded(dateKey: '2026-12-03'));
        await _tick();
        safetyBloc.add(const GuardSafetyLoaded(dateKey: '2026-12-04'));
        await _tick();
        expect(safetyTokens[0].isCancelled, isTrue);
        await safetyBloc.close();
        expect(safetyTokens[1].isCancelled, isTrue);
      },
    );
  });

  group('HN-031/032 — AccountingOps 7 BLoCs hủy Cancellation khi reload và close()', () {
    late _MockAccountingRepo ops;
    late _MockAccountingDetailRepo detail;
    const m1 = AccountingMonth(year: 2026, month: 11);
    const m2 = AccountingMonth(year: 2026, month: 12);

    setUp(() {
      ops = _MockAccountingRepo();
      detail = _MockAccountingDetailRepo();
      when(
        () => ops.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<AccountingPeriodInfo>>().future);
      when(
        () => ops.getFinanceReport(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<FinanceReportSummary>>().future);
      when(
        () => ops.getProcurementOverview(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<ProcurementOverview>>().future);
      when(
        () => ops.getAccountingSummary(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<AccountingSummaryReport>>().future);
      when(
        () => ops.getFinanceClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<FinanceClassroom>>>().future);
      when(
        () => ops.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<InvoicePageData>>().future);
      when(
        () => ops.getDebtReport(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<DebtReportData>>().future);
      when(
        () => ops.getFeeSchedules(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<FeeScheduleEntry>>>().future);
      when(
        () => ops.getRefundRequests(
          invoiceId: any(named: 'invoiceId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<List<TuitionRefundEntry>>>().future);
      when(
        () => ops.getPayrollByMonth(
          month: any(named: 'month'),
          year: any(named: 'year'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<PayrollMonthSummary>>().future);
      when(
        () => ops.getExpenseOrders(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<ExpenseOrderItem>>>().future);
      when(
        () => ops.getPurchaseExpenses(
          any(),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<PurchaseExpensePageData>>().future);
      when(
        () => ops.getOperatingExpenseRequests(
          status: any(named: 'status'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<List<OperatingExpenseRequestItem>>>().future);
      when(
        () => ops.getOperatingExpenses(
          any(),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<OperatingExpensePageData>>().future);
      when(
        () => ops.getCashbook(
          fromDateKey: any(named: 'fromDateKey'),
          toDateKey: any(named: 'toDateKey'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<CashbookSnapshot>>().future);
      when(
        () => ops.getPayrollAuditLogs(
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<PayrollAuditPageData>>().future);
      when(
        () => ops.getInvoicePayments(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<InvoicePaymentRecord>>>().future);
      when(
        () => detail.getInvoiceAdjustments(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<InvoiceAdjustmentRecord>>>().future);
      when(
        () => detail.getStudentTuition(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<AccountantInvoice>>>().future);
      when(
        () => detail.getSavedReports(
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<List<SavedPeriodicReport>>>().future);
      when(
        () => detail.getSavedReportDetail(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<SavedPeriodicReport>>().future);
    });

    test('tất cả 7 BLoC accounting_ops hủy Cancellation cũ khi restartable và khi close()', () async {
      final cashTokens = <Cancellation>[];
      when(
        () => ops.getCashbook(
          fromDateKey: any(named: 'fromDateKey'),
          toDateKey: any(named: 'toDateKey'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, cashTokens);
        return Completer<Result<CashbookSnapshot>>().future;
      });
      final cashBloc = AccountantCashbookBloc(ops, initialMonth: m1)..add(const AccountantCashbookMonthChanged(m1));
      await _tick();
      cashBloc.add(const AccountantCashbookMonthChanged(m2));
      await _tick();
      expect(cashTokens[0].isCancelled, isTrue);
      await cashBloc.close();
      expect(cashTokens[1].isCancelled, isTrue);

      final expTokens = <Cancellation>[];
      when(() => ops.getExpenseOrders(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        _captureCancel(inv, expTokens);
        return Completer<Result<List<ExpenseOrderItem>>>().future;
      });
      final expBloc = AccountantExpensesBloc(ops, initialMonth: m1)..add(const AccountantExpensesMonthChanged(m1));
      await _tick();
      expBloc.add(const AccountantExpensesMonthChanged(m2));
      await _tick();
      expect(expTokens[0].isCancelled, isTrue);
      await expBloc.close();
      expect(expTokens[1].isCancelled, isTrue);

      final detailTokens = <Cancellation>[];
      when(() => detail.getStudentTuition(any(), cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        _captureCancel(inv, detailTokens);
        return Completer<Result<List<AccountantInvoice>>>().future;
      });
      final detailBloc = AccountantInvoiceDetailBloc(ops, detail)..add(const AccountantStudentTuitionLoaded('s1'));
      await _tick();
      detailBloc.add(const AccountantStudentTuitionLoaded('s2'));
      await _tick();
      expect(detailTokens[0].isCancelled, isTrue);
      await detailBloc.close();
      expect(detailTokens[1].isCancelled, isTrue);

      final ovTokens = <Cancellation>[];
      when(() => ops.getFinanceReport(any(), cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        _captureCancel(inv, ovTokens);
        return Completer<Result<FinanceReportSummary>>().future;
      });
      final ovBloc = AccountantOverviewBloc(ops, initialMonth: m1)..add(const AccountantOverviewMonthChanged(m1));
      await _tick();
      ovBloc.add(const AccountantOverviewMonthChanged(m2));
      await _tick();
      expect(ovTokens[0].isCancelled, isTrue);
      await ovBloc.close();
      expect(ovTokens[1].isCancelled, isTrue);

      final queueTokens = <Cancellation>[];
      when(
        () => ops.getRefundRequests(
          invoiceId: any(named: 'invoiceId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, queueTokens);
        return Completer<Result<List<TuitionRefundEntry>>>().future;
      });
      final queueBloc = AccountantPendingQueueBloc(ops)..add(const AccountantPendingQueueLoaded(m1));
      await _tick();
      queueBloc.add(const AccountantPendingQueueLoaded(m2));
      await _tick();
      expect(queueTokens[0].isCancelled, isTrue);
      await queueBloc.close();
      expect(queueTokens[1].isCancelled, isTrue);

      final reportTokens = <Cancellation>[];
      when(
        () => detail.getSavedReports(
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, reportTokens);
        return Completer<Result<List<SavedPeriodicReport>>>().future;
      });
      final reportBloc = AccountantQuickReportBloc(ops, detail)..add(const AccountantQuickReportLoaded(m1));
      await _tick();
      reportBloc.add(const AccountantQuickReportLoaded(m2));
      await _tick();
      expect(reportTokens[0].isCancelled, isTrue);
      await reportBloc.close();
      expect(reportTokens[1].isCancelled, isTrue);

      final tuitionTokens = <Cancellation>[];
      when(
        () => ops.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, tuitionTokens);
        return Completer<Result<InvoicePageData>>().future;
      });
      final tuitionBloc = AccountantTuitionBloc(ops, initialMonth: m1)..add(const AccountantTuitionMonthChanged(m1));
      await _tick();
      tuitionBloc.add(const AccountantTuitionMonthChanged(m2));
      await _tick();
      expect(tuitionTokens[0].isCancelled, isTrue);
      await tuitionBloc.close();
      expect(tuitionTokens[1].isCancelled, isTrue);
    });
  });

  group('HN-031/032 — KitchenOps 4 BLoCs & StaffTasksBloc hủy Cancellation khi reload và close()', () {
    test('ChefDailyBloc, ChefKitchenHistoryBloc, ChefMenusBloc, ChefSafetyInventoryBloc và StaffTasksBloc', () async {
      final kRepo = _MockKitchenRepo();
      when(
        () => kRepo.getServingOperations(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<List<MealServingOperation>>>().future);
      when(
        () => kRepo.getReconciliation(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<KitchenReconciliationReport>>().future);
      when(
        () => kRepo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<List<KitchenWeeklyMenu>>>().future);
      when(
        () => kRepo.getDishes(
          search: any(named: 'search'),
          category: any(named: 'category'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => Completer<Result<List<KitchenDish>>>().future);
      when(
        () => kRepo.getFoodSamples(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenFoodSample>>>().future);
      when(
        () => kRepo.getInventoryAlerts(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<KitchenInventoryAlerts>>().future);
      when(
        () => kRepo.getInventory(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenInventoryLot>>>().future);
      when(
        () => kRepo.getIngredients(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenIngredient>>>().future);
      when(
        () => kRepo.getKitchenRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenRequest>>>().future);
      when(
        () => kRepo.getProcurementItems(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<ProcurementCatalogItem>>>().future);
      when(
        () => kRepo.getProcurementRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenProcurementRequest>>>().future);
      when(
        () => kRepo.getSuppliers(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenSupplier>>>().future);
      when(
        () => kRepo.getEquipments(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => Completer<Result<List<KitchenEquipment>>>().future);

      final dailyTokens = <Cancellation>[];
      when(
        () => kRepo.getDailyServingPlan(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, dailyTokens);
        return Completer<Result<DailyServingPlan>>().future;
      });
      final dailyBloc = ChefDailyBloc(kRepo)..add(const ChefDailyLoaded(dateKey: '2026-12-03'));
      await _tick();
      dailyBloc.add(const ChefDailyLoaded(dateKey: '2026-12-04'));
      await _tick();
      expect(dailyTokens[0].isCancelled, isTrue);
      await dailyBloc.close();
      expect(dailyTokens[1].isCancelled, isTrue);

      final historyTokens = <Cancellation>[];
      when(
        () => kRepo.getInventoryTransactions(
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, historyTokens);
        return Completer<Result<List<KitchenInventoryTransaction>>>().future;
      });
      final historyBloc = ChefKitchenHistoryBloc(kRepo)
        ..add(const ChefKitchenHistoryTransactionsLoaded(type: 'import'));
      await _tick();
      historyBloc.add(const ChefKitchenHistoryTransactionsLoaded(type: 'export'));
      await _tick();
      expect(historyTokens[0].isCancelled, isTrue);
      await historyBloc.close();
      expect(historyTokens[1].isCancelled, isTrue);

      final menuTokens = <Cancellation>[];
      when(() => kRepo.getKitchenClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        _captureCancel(inv, menuTokens);
        return Completer<Result<List<KitchenClassroomSummary>>>().future;
      });
      final menusBloc = ChefMenusBloc(kRepo)..add(const ChefMenusStarted());
      await _tick();
      menusBloc.add(const ChefMenusStarted());
      await _tick();
      expect(menuTokens[0].isCancelled, isTrue);
      await menusBloc.close();
      expect(menuTokens[1].isCancelled, isTrue);

      final safetyTokens = <Cancellation>[];
      when(
        () => kRepo.getSafetyDay(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, safetyTokens);
        return Completer<Result<KitchenSafetyDayReport>>().future;
      });
      final safetyBloc = ChefSafetyInventoryBloc(kRepo)..add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-03'));
      await _tick();
      safetyBloc.add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-04'));
      await _tick();
      expect(safetyTokens[0].isCancelled, isTrue);
      await safetyBloc.close();
      expect(safetyTokens[1].isCancelled, isTrue);

      final staffRepo = _MockStaffTasksRepo();
      final taskTokens = <Cancellation>[];
      when(
        () => staffRepo.listTasks(
          department: any(named: 'department'),
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        _captureCancel(inv, taskTokens);
        return Completer<Result<List<PrincipalTask>>>().future;
      });
      final tasksBloc = StaffTasksBloc(staffRepo)..add(const StaffTasksLoaded(departmentFilter: 'kitchen'));
      await _tick();
      tasksBloc.add(const StaffTasksLoaded(departmentFilter: 'security'));
      await _tick();
      expect(taskTokens[0].isCancelled, isTrue);
      await tasksBloc.close();
      expect(taskTokens[1].isCancelled, isTrue);
    });
  });

  group('HN-027-M8 — Chỉ cho phép ảnh HTTPS ở GuardPickerPhotoCard & HandoverPickerPhotoCard', () {
    Widget wrap(Widget child) => MaterialApp(
      theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(body: child),
    );

    testWidgets('chặn http://, javascript: và URL sai định dạng (không tạo Image.network)', (tester) async {
      for (final badUrl in const [
        'http://insecure.example.com/photo.jpg',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'https:///missing-host.jpg',
        'not a valid url :::',
      ]) {
        await tester.pumpWidget(
          wrap(
            Column(
              children: [
                GuardPickerPhotoCard(photoUrl: badUrl, pickerName: 'Bố Minh'),
                HandoverPickerPhotoCard(photoUrl: badUrl),
              ],
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(Image), findsNothing, reason: 'URL không phải HTTPS "$badUrl" phải bị chặn');
        expect(find.byIcon(Icons.broken_image_outlined), findsNWidgets(2));
      }

      // Khi photoUrl null/rỗng, HandoverPickerPhotoCard hiện trạng thái chưa có ảnh và GuardPickerPhotoCard ẩn gọn.
      await tester.pumpWidget(
        wrap(
          const Column(
            children: [
              GuardPickerPhotoCard(photoUrl: '   '),
              HandoverPickerPhotoCard(photoUrl: '   '),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.badge_outlined), findsOneWidget);
    });
  });
}
