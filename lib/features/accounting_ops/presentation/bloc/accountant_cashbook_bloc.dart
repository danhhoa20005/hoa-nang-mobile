import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_cashbook_event.dart';
part 'accountant_cashbook_state.dart';

/// BLoC quản lý Sổ quỹ, Đối soát cuối ngày và Nhật ký kiểm toán lương (`category=payroll`).
class AccountantCashbookBloc extends Bloc<AccountantCashbookEvent, AccountantCashbookState> {
  AccountantCashbookBloc(this._repo, {AccountingMonth? initialMonth})
    : super(AccountantCashbookState(month: initialMonth)) {
    on<AccountantCashbookStarted>(_onStarted, transformer: restartable());
    on<AccountantCashbookMonthChanged>(_onMonthChanged, transformer: restartable());
    on<AccountantCashbookSegmentChanged>(_onSegmentChanged);
    on<AccountantCashbookRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantReconciliationSaved>(_onReconciliationSaved, transformer: droppable());
  }

  final AccountingOpsRepository _repo;

  Future<void> _onStarted(AccountantCashbookStarted event, Emitter<AccountantCashbookState> emit) async {
    final target = event.month ?? state.month;
    emit(
      state.copyWith(
        month: target,
        status: LoadStatus.loading,
        clearFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
      ),
    );
    await _load(target, emit);
  }

  Future<void> _onMonthChanged(AccountantCashbookMonthChanged event, Emitter<AccountantCashbookState> emit) async {
    emit(
      state.copyWith(
        month: event.month,
        status: LoadStatus.loading,
        clearFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
      ),
    );
    await _load(event.month, emit);
  }

  void _onSegmentChanged(AccountantCashbookSegmentChanged event, Emitter<AccountantCashbookState> emit) {
    emit(state.copyWith(segment: event.segment));
  }

  Future<void> _onRefreshed(AccountantCashbookRefreshed event, Emitter<AccountantCashbookState> emit) async {
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : state.status,
        clearFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
      ),
    );
    await _load(state.month, emit);
  }

  Future<void> _load(AccountingMonth month, Emitter<AccountantCashbookState> emit) async {
    final c = Cancellation();
    final results = await (
      _repo.getCashbook(fromDateKey: month.fromDateKey, toDateKey: month.toDateKey, cancellation: c),
      _repo.getAccountingSummary(month.monthKey, cancellation: c),
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      _repo.getPayrollAuditLogs(cancellation: c),
    ).wait;

    final (cashRes, summaryRes, periodRes, auditRes) = results;
    if (cashRes.failureOrNull is CancelledFailure) return;

    if (!cashRes.isSuccess && !summaryRes.isSuccess && !auditRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: cashRes.failureOrNull ?? summaryRes.failureOrNull));
      return;
    }

    emit(
      state.copyWith(
        status: LoadStatus.success,
        cashbook: cashRes.valueOrNull,
        summary: summaryRes.valueOrNull,
        periodInfo: periodRes.valueOrNull,
        auditLogs: auditRes.valueOrNull ?? state.auditLogs,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  /// Lưu đối soát cuối ngày — chờ xác nhận từ server rồi tải lại toàn bộ số liệu đối chiếu.
  Future<void> _onReconciliationSaved(
    AccountantReconciliationSaved event,
    Emitter<AccountantCashbookState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await _repo.saveDailyReconciliation(event.input);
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
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }
}
