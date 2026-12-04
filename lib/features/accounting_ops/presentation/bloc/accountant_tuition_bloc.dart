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
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_tuition_event.dart';
part 'accountant_tuition_state.dart';

/// BLoC điều phối toàn bộ nghiệp vụ Học phí, Công nợ, Biểu phí & Hoàn học phí.
///
/// SECURITY: Không cập nhật số tiền lạc quan (optimistic update); mọi ghi nhận
/// thanh toán, điều chỉnh hay hoàn phí đều chờ server xác nhận rồi tải lại sổ.
class AccountantTuitionBloc extends Bloc<AccountantTuitionEvent, AccountantTuitionState> {
  AccountantTuitionBloc(this._repo, {AccountingMonth? initialMonth})
    : super(AccountantTuitionState(month: initialMonth)) {
    on<AccountantTuitionStarted>(
      (e, emit) => _startMonthLoad(emit, e.month ?? state.month, loadClassrooms: true),
      transformer: restartable(),
    );
    on<AccountantTuitionMonthChanged>(
      (e, emit) => _startMonthLoad(emit, e.month, clearPreview: true),
      transformer: restartable(),
    );
    on<AccountantTuitionSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<AccountantTuitionRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantTuitionClassroomChanged>(_onClassroomChanged, transformer: restartable());
    on<AccountantTuitionStatusFilterChanged>(_onStatusFilterChanged, transformer: restartable());
    on<AccountantTuitionSearchChanged>((e, emit) async {
      emit(state.copyWith(searchQuery: e.query));
      await _loadInvoicesOnly(emit);
    }, transformer: restartable());
    on<AccountantTuitionPaymentRecorded>(
      (e, emit) => _runOk(emit, () => _repo.recordPayment(e.input), PureL10n.pAcctPaymentRecordedSuccess()),
      transformer: droppable(),
    );
    on<AccountantTuitionAdjusted>(
      (e, emit) => _runOk(emit, () => _repo.adjustInvoice(e.input), PureL10n.pAcctInvoiceAdjustedSuccess()),
      transformer: droppable(),
    );
    on<AccountantTuitionBulkPreviewed>(_onBulkPreviewed, transformer: restartable());
    on<AccountantTuitionBulkCreated>(
      (e, emit) => _runMutation(emit, () => _repo.createBulkTuition(e.input), clearPreview: true),
      transformer: droppable(),
    );
    on<AccountantTuitionBulkPreviewCleared>((_, emit) => emit(state.copyWith(clearBulkPreview: true)));
    on<AccountantTuitionDebtReminded>(_onDebtReminded, transformer: droppable());
    on<AccountantTuitionFeeScheduleSaved>(
      (e, emit) => _runOk(emit, () => _repo.saveFeeSchedule(e.input), PureL10n.pAcctFeeScheduleSavedSuccess()),
      transformer: droppable(),
    );
    on<AccountantTuitionFeeScheduleDeleted>(
      (e, emit) => _runOk(emit, () => _repo.deleteFeeSchedule(e.scheduleId), PureL10n.pAcctFeeScheduleDeletedSuccess()),
      transformer: droppable(),
    );
    on<AccountantTuitionRefundCreated>(
      (e, emit) => _runOk(emit, () => _repo.createRefundRequest(e.input), PureL10n.pAcctRefundCreatedSuccess()),
      transformer: droppable(),
    );
    on<AccountantTuitionRefundPaid>(
      (e, emit) => _runOk(emit, () => _repo.payRefundRequest(e.input), PureL10n.pAcctRefundPaidSuccess()),
      transformer: droppable(),
    );
    on<AccountantTuitionPaymentsLoaded>(_onPaymentsLoaded, transformer: restartable());
    on<AccountantTuitionReceiptLoaded>(_onReceiptLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _repo;
  Cancellation? _loadCancel;
  Cancellation? _invoicesCancel;
  Cancellation? _paymentsCancel;
  Cancellation? _receiptCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    _paymentsCancel?.cancel();
    _receiptCancel?.cancel();
    return super.close();
  }

  Future<void> _startMonthLoad(
    Emitter<AccountantTuitionState> emit,
    AccountingMonth month, {
    bool loadClassrooms = false,
    bool clearPreview = false,
  }) async {
    emit(
      state.copyWith(
        month: month,
        status: LoadStatus.loading,
        clearFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearBulkPreview: clearPreview,
      ),
    );
    await _loadAll(emit, month: month, loadClassrooms: loadClassrooms);
  }

  Future<void> _onRefreshed(AccountantTuitionRefreshed event, Emitter<AccountantTuitionState> emit) async {
    if (event.loadMoreInvoices) {
      if (state.loadingMoreInvoices || !state.hasMoreInvoices) return;
      emit(state.copyWith(loadingMoreInvoices: true, clearSubmitFailure: true));
      await _loadInvoicesOnly(emit, page: state.invoicePage + 1, append: true);
      return;
    }
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : state.status,
        clearClassroomFilter: event.clearFilters,
        clearStatusFilter: event.clearFilters,
        searchQuery: event.clearFilters ? '' : state.searchQuery,
        clearFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onClassroomChanged(AccountantTuitionClassroomChanged e, Emitter<AccountantTuitionState> emit) async {
    emit(
      state.copyWith(
        classroomFilter: e.classroomId,
        clearClassroomFilter: e.classroomId == null,
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onStatusFilterChanged(
    AccountantTuitionStatusFilterChanged e,
    Emitter<AccountantTuitionState> emit,
  ) async {
    emit(
      state.copyWith(
        statusFilter: e.statusFilter,
        clearStatusFilter: e.statusFilter == null,
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
      ),
    );
    await _loadInvoicesOnly(emit);
  }

  Future<void> _loadAll(
    Emitter<AccountantTuitionState> emit, {
    required AccountingMonth month,
    bool loadClassrooms = false,
  }) async {
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final apiStatus = state.statusFilter == 'overdue' ? null : state.statusFilter;
    final futures = await (
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      loadClassrooms || state.classrooms.isEmpty
          ? _repo.getFinanceClassrooms(cancellation: c)
          : Future.value(Result<List<FinanceClassroom>>.success(state.classrooms)),
      _repo.getInvoices(
        periodKey: month.periodKey,
        classroomId: state.classroomFilter,
        status: apiStatus,
        search: state.searchQuery,
        cancellation: c,
      ),
      _repo.getDebtReport(periodKey: month.periodKey, classroomId: state.classroomFilter, cancellation: c),
      _repo.getFeeSchedules(month.periodKey, cancellation: c),
      _repo.getRefundRequests(cancellation: c),
    ).wait;
    if (emit.isDone) return;

    final (periodRes, classRes, invRes, debtRes, schedRes, refundRes) = futures;
    if (invRes.failureOrNull is CancelledFailure) return;

    if (!invRes.isSuccess && !debtRes.isSuccess && !schedRes.isSuccess && !refundRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: invRes.failureOrNull ?? debtRes.failureOrNull));
      return;
    }

    final pageData = invRes.valueOrNull;
    final rawInvoices = pageData?.items ?? state.invoices;
    final filtered = state.statusFilter == 'overdue'
        ? rawInvoices.where((inv) => inv.isOverdue()).toList(growable: false)
        : rawInvoices;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        periodInfo: periodRes.valueOrNull ?? state.periodInfo,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        invoices: filtered,
        invoicePage: pageData?.page ?? 1,
        invoiceTotalPages: pageData?.totalPages ?? 1,
        invoiceTotal: pageData?.total ?? filtered.length,
        loadingMoreInvoices: false,
        debtReport: debtRes.valueOrNull ?? state.debtReport,
        feeSchedules: schedRes.valueOrNull ?? state.feeSchedules,
        refundRequests: refundRes.valueOrNull ?? state.refundRequests,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _loadInvoicesOnly(Emitter<AccountantTuitionState> emit, {int page = 1, bool append = false}) async {
    _invoicesCancel?.cancel();
    final c = _invoicesCancel = Cancellation();
    final apiStatus = state.statusFilter == 'overdue' ? null : state.statusFilter;
    final res = await _repo.getInvoices(
      periodKey: state.month.periodKey,
      classroomId: state.classroomFilter,
      status: apiStatus,
      search: state.searchQuery,
      page: page,
      cancellation: c,
    );
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(
          state.copyWith(
            status: LoadStatus.success,
            loadingMoreInvoices: false,
            submitStatus: SubmitStatus.failure,
            submitFailure: f,
          ),
        );
      },
      (pageData) {
        final incoming = state.statusFilter == 'overdue'
            ? pageData.items.where((inv) => inv.isOverdue()).toList(growable: false)
            : pageData.items;
        final merged = append
            ? <AccountantInvoice>[
                ...state.invoices,
                ...incoming.where((inv) => !state.invoices.any((old) => old.id == inv.id)),
              ]
            : incoming;
        emit(
          state.copyWith(
            status: LoadStatus.success,
            invoices: List.unmodifiable(merged),
            invoicePage: pageData.page,
            invoiceTotalPages: pageData.totalPages,
            invoiceTotal: pageData.total,
            loadingMoreInvoices: false,
            lastUpdated: DateTime.now(),
          ),
        );
      },
    );
  }

  Future<void> _runOk<T>(Emitter<AccountantTuitionState> emit, Future<Result<T>> Function() action, String msg) =>
      _runMutation(emit, () async => (await action()).map((_) => msg));

  Future<void> _runMutation(
    Emitter<AccountantTuitionState> emit,
    Future<Result<String>> Function() action, {
    bool clearPreview = false,
  }) async {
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
        emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: msg, clearBulkPreview: clearPreview));
        await _loadAll(emit, month: state.month);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _onBulkPreviewed(AccountantTuitionBulkPreviewed event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(bulkPreviewLoading: true, clearSubmitFailure: true));
    final res = await _repo.previewBulkTuition(event.input);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(bulkPreviewLoading: false, submitStatus: SubmitStatus.failure, submitFailure: f)),
      (preview) => emit(state.copyWith(bulkPreviewLoading: false, bulkPreview: preview)),
    );
  }

  Future<void> _onDebtReminded(AccountantTuitionDebtReminded event, Emitter<AccountantTuitionState> emit) =>
      _runMutation(
        emit,
        () async => (await _repo.sendDebtReminders(
          periodKey: state.month.periodKey,
          classroomId: state.classroomFilter,
          overdueOnly: event.overdueOnly,
        )).map((r) => r.message),
      );

  Future<void> _onPaymentsLoaded(AccountantTuitionPaymentsLoaded event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(paymentsStatus: LoadStatus.loading, invoicePayments: const [], clearReceipt: true));
    _paymentsCancel?.cancel();
    final res = await _repo.getInvoicePayments(event.invoiceId, cancellation: _paymentsCancel = Cancellation());
    if (emit.isDone || res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(paymentsStatus: LoadStatus.failure, submitFailure: f)),
      (items) => emit(
        state.copyWith(paymentsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success, invoicePayments: items),
      ),
    );
  }

  Future<void> _onReceiptLoaded(AccountantTuitionReceiptLoaded event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(receiptStatus: LoadStatus.loading, clearReceipt: true));
    _receiptCancel?.cancel();
    final res = await _repo.getPaymentReceipt(event.paymentId, cancellation: _receiptCancel = Cancellation());
    if (emit.isDone || res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(receiptStatus: LoadStatus.failure, submitFailure: f)),
      (receipt) => emit(state.copyWith(receiptStatus: LoadStatus.success, selectedReceipt: receipt)),
    );
  }
}
