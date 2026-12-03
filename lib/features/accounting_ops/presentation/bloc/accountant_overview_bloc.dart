import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_overview_event.dart';
part 'accountant_overview_state.dart';

/// BLoC tải dữ liệu tổng quan tài chính theo tháng cho Tab 1 của Kế toán.
class AccountantOverviewBloc extends Bloc<AccountantOverviewEvent, AccountantOverviewState> {
  AccountantOverviewBloc(this._repo, {AccountingMonth? initialMonth})
    : super(AccountantOverviewState(month: initialMonth)) {
    on<AccountantOverviewStarted>(_onStarted, transformer: restartable());
    on<AccountantOverviewMonthChanged>(_onMonthChanged, transformer: restartable());
    on<AccountantOverviewRefreshed>(_onRefreshed, transformer: droppable());
  }

  final AccountingOpsRepository _repo;

  Future<void> _onStarted(AccountantOverviewStarted event, Emitter<AccountantOverviewState> emit) async {
    final target = event.month ?? state.month;
    emit(state.copyWith(month: target, status: LoadStatus.loading, clearFailure: true));
    await _load(target, emit);
  }

  Future<void> _onMonthChanged(AccountantOverviewMonthChanged event, Emitter<AccountantOverviewState> emit) async {
    emit(state.copyWith(month: event.month, status: LoadStatus.loading, clearFailure: true));
    await _load(event.month, emit);
  }

  Future<void> _onRefreshed(AccountantOverviewRefreshed event, Emitter<AccountantOverviewState> emit) async {
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _load(state.month, emit);
  }

  Future<void> _load(AccountingMonth month, Emitter<AccountantOverviewState> emit) async {
    final c = Cancellation();
    final periodKey = month.periodKey;
    final monthKey = month.monthKey;

    final results = await (
      _repo.getFinanceReport(periodKey, cancellation: c),
      _repo.getAccountingPeriod(monthKey, cancellation: c),
      _repo.getProcurementOverview(periodKey, cancellation: c),
      _repo.getDebtReport(periodKey: periodKey, limit: 20, cancellation: c),
      _repo.getPayrollByMonth(month: month.month, year: month.year, cancellation: c),
      _repo.getAccountingSummary(monthKey, cancellation: c),
    ).wait;

    final (financeRes, periodRes, procRes, debtRes, payrollRes, summaryRes) = results;

    if (financeRes.failureOrNull is CancelledFailure) return;

    final primaryFailure = financeRes.failureOrNull;
    final anySuccess =
        financeRes.isSuccess || periodRes.isSuccess || procRes.isSuccess || debtRes.isSuccess || summaryRes.isSuccess;

    if (!anySuccess && primaryFailure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: primaryFailure));
      return;
    }

    emit(
      state.copyWith(
        status: LoadStatus.success,
        financeReport: financeRes.valueOrNull,
        periodInfo: periodRes.valueOrNull,
        procurement: procRes.valueOrNull,
        debtReport: debtRes.valueOrNull,
        payrollSummary: payrollRes.valueOrNull,
        accountingSummary: summaryRes.valueOrNull,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }
}
