import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_expenses_event.dart';
part 'accountant_expenses_state.dart';

/// BLoC quản lý Bảng lương (che lương mặc định), Chi mua sắm & Chi vận hành.
///
/// SECURITY:
/// - Không có thao tác chuyển trạng thái `confirmed` (chỉ dành cho Hiệu trưởng).
/// - Không cập nhật tiền lạc quan; luôn chờ server xác nhận rồi tải lại dữ liệu.
class AccountantExpensesBloc extends Bloc<AccountantExpensesEvent, AccountantExpensesState> {
  AccountantExpensesBloc(this._repo, {AccountingMonth? initialMonth})
    : super(AccountantExpensesState(month: initialMonth)) {
    on<AccountantExpensesStarted>(_onStarted, transformer: restartable());
    on<AccountantExpensesMonthChanged>(_onMonthChanged, transformer: restartable());
    on<AccountantExpensesSegmentChanged>(_onSegmentChanged);
    on<AccountantExpensesRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantSalaryRevealToggled>(_onSalaryRevealToggled);
    on<AccountantSalaryHidden>(_onSalaryHidden);
    on<AccountantPayrollAdjusted>(_onPayrollAdjusted, transformer: droppable());
    on<AccountantPayrollMarkedReviewed>(_onPayrollReviewed, transformer: droppable());
    on<AccountantPayrollMarkedPaid>(_onPayrollPaid, transformer: droppable());
    on<AccountantPurchaseExpenseRecorded>(_onPurchaseRecorded, transformer: droppable());
    on<AccountantOperatingRequestCreated>(_onOperatingRequestCreated, transformer: droppable());
    on<AccountantOperatingExpenseRecorded>(_onOperatingExpenseRecorded, transformer: droppable());
  }

  final AccountingOpsRepository _repo;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(AccountantExpensesStarted event, Emitter<AccountantExpensesState> emit) async {
    final target = event.month ?? state.month;
    final monthChanged = target != state.month;
    emit(
      state.copyWith(
        month: target,
        status: LoadStatus.loading,
        clearPeriodInfo: monthChanged,
        clearPayrollSummary: monthChanged,
        clearPurchaseExpenses: monthChanged,
        clearOperatingExpenses: monthChanged,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
      ),
    );
    await _load(target, emit);
  }

  Future<void> _onMonthChanged(AccountantExpensesMonthChanged event, Emitter<AccountantExpensesState> emit) async {
    emit(
      state.copyWith(
        month: event.month,
        status: LoadStatus.loading,
        clearPeriodInfo: true,
        clearPayrollSummary: true,
        clearPurchaseExpenses: true,
        clearOperatingExpenses: true,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
      ),
    );
    await _load(event.month, emit);
  }

  void _onSegmentChanged(AccountantExpensesSegmentChanged event, Emitter<AccountantExpensesState> emit) {
    emit(state.copyWith(segment: event.segment));
  }

  Future<void> _onRefreshed(AccountantExpensesRefreshed event, Emitter<AccountantExpensesState> emit) async {
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : state.status,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _load(state.month, emit);
  }

  void _onSalaryRevealToggled(AccountantSalaryRevealToggled event, Emitter<AccountantExpensesState> emit) {
    emit(state.copyWith(salaryRevealed: !state.salaryRevealed));
  }

  void _onSalaryHidden(AccountantSalaryHidden event, Emitter<AccountantExpensesState> emit) {
    if (state.salaryRevealed) emit(state.copyWith(salaryRevealed: false));
  }

  Future<void> _load(AccountingMonth month, Emitter<AccountantExpensesState> emit) async {
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final results = await (
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      _repo.getPayrollByMonth(month: month.month, year: month.year, cancellation: c),
      _repo.getExpenseOrders(cancellation: c),
      _repo.getPurchaseExpenses(month.periodKey, cancellation: c),
      _repo.getOperatingExpenseRequests(status: 'all', cancellation: c),
      _repo.getOperatingExpenses(month.monthKey, cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled) return;

    final (periodRes, payrollRes, ordersRes, purchaseRes, opReqRes, opExpRes) = results;
    final failures = [
      periodRes.failureOrNull,
      payrollRes.failureOrNull,
      ordersRes.failureOrNull,
      purchaseRes.failureOrNull,
      opReqRes.failureOrNull,
      opExpRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    final anyOk =
        payrollRes.isSuccess ||
        ordersRes.isSuccess ||
        purchaseRes.isSuccess ||
        opReqRes.isSuccess ||
        opExpRes.isSuccess;
    if (!anyOk) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: payrollRes.failureOrNull ?? purchaseRes.failureOrNull ?? failures.firstOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }

    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        periodInfo: periodRes.valueOrNull,
        clearPeriodInfo: !periodRes.isSuccess,
        payrollSummary: payrollRes.valueOrNull,
        clearPayrollSummary: !payrollRes.isSuccess,
        expenseOrders: ordersRes.valueOrNull ?? state.expenseOrders,
        purchaseExpenses: purchaseRes.valueOrNull,
        clearPurchaseExpenses: !purchaseRes.isSuccess,
        operatingRequests: opReqRes.valueOrNull ?? state.operatingRequests,
        operatingExpenses: opExpRes.valueOrNull,
        clearOperatingExpenses: !opExpRes.isSuccess,
        lastUpdated: DateTime.now(),
        clearFailure: true,
        clearWriteRecoveryFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
      ),
    );
  }

  Future<void> _runMutation(Emitter<AccountantExpensesState> emit, Future<Result<String>> Function() action) async {
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await action();
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        final isRecovery = f is TimeoutFailure || f is NetworkFailure || f is ConflictFailure;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: f,
            writeRecoveryFailure: isRecovery ? f : null,
            clearWriteRecoveryFailure: !isRecovery,
          ),
        );
      },
      (msg) async {
        emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: msg));
        await _load(state.month, emit);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _onPayrollAdjusted(AccountantPayrollAdjusted event, Emitter<AccountantExpensesState> emit) =>
      _runMutation(
        emit,
        () async =>
            (await _repo.updatePayrollAdjustments(event.input)).map((_) => PureL10n.pAcctPayrollAdjustedSuccess()),
      );

  Future<void> _onPayrollReviewed(AccountantPayrollMarkedReviewed event, Emitter<AccountantExpensesState> emit) =>
      _runMutation(
        emit,
        () async =>
            (await _repo.markPayrollReviewed(event.payrollId)).map((_) => PureL10n.pAcctPayrollReviewedSuccess()),
      );

  Future<void> _onPayrollPaid(AccountantPayrollMarkedPaid event, Emitter<AccountantExpensesState> emit) => _runMutation(
    emit,
    () async => (await _repo.markPayrollPaid(event.input)).map((_) => PureL10n.pAcctPayrollPaidSuccess()),
  );

  Future<void> _onPurchaseRecorded(AccountantPurchaseExpenseRecorded event, Emitter<AccountantExpensesState> emit) =>
      _runMutation(
        emit,
        () async =>
            (await _repo.recordPurchaseExpense(event.input)).map((_) => PureL10n.pAcctPurchaseRecordedSuccess()),
      );

  Future<void> _onOperatingRequestCreated(
    AccountantOperatingRequestCreated event,
    Emitter<AccountantExpensesState> emit,
  ) => _runMutation(
    emit,
    () async =>
        (await _repo.createOperatingExpenseRequest(event.input))
            .map((_) => PureL10n.pAcctOperatingRequestCreatedSuccess()),
  );

  Future<void> _onOperatingExpenseRecorded(
    AccountantOperatingExpenseRecorded event,
    Emitter<AccountantExpensesState> emit,
  ) => _runMutation(
    emit,
    () async =>
        (await _repo.recordOperatingExpense(event.input)).map((_) => PureL10n.pAcctOperatingExpenseRecordedSuccess()),
  );
}
