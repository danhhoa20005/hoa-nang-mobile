import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/pending_write_marker_tracker.dart';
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
  AccountantTuitionBloc(this._repo, {AccountingMonth? initialMonth, ScopedPendingWriteTracker? pendingWriteTracker})
    : _pendingTracker = pendingWriteTracker,
      super(AccountantTuitionState(month: initialMonth)) {
    on<AccountantTuitionScopeLoadEvent>(_onScopeLoad, transformer: restartable());
    on<AccountantTuitionUiStateEvent>(
      (e, emit) => emit(switch (e) {
        AccountantTuitionSegmentChanged(:final segment) => state.copyWith(segment: segment),
        AccountantTuitionBulkPreviewCleared() => state.copyWith(clearBulkPreview: true),
      }),
    );
    on<AccountantTuitionRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantTuitionClassroomChanged>(_onClassroomChanged, transformer: restartable());
    on<AccountantTuitionInvoiceFilterEvent>(_onInvoiceFilterChanged, transformer: restartable());
    on<AccountantTuitionBulkPreviewed>(_onBulkPreviewed, transformer: restartable());
    on<AccountantTuitionInvoiceWriteEvent>(_onInvoiceWrite, transformer: droppable());
    on<AccountantTuitionFeeScheduleWriteEvent>(_onFeeScheduleWrite, transformer: droppable());
    on<AccountantTuitionRefundWriteEvent>(_onRefundWrite, transformer: droppable());
    on<AccountantTuitionPaymentsLoaded>(_onPaymentsLoaded, transformer: restartable());
    on<AccountantTuitionReceiptLoaded>(_onReceiptLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _repo;
  final ScopedPendingWriteTracker? _pendingTracker;
  Cancellation? _loadCancel;
  Cancellation? _invoicesCancel;
  Cancellation? _paymentsCancel;
  Cancellation? _receiptCancel;
  bool _writeInFlight = false;
  bool _hydratedMarker = false;
  ({AccountingMonth month, String? classroomId})? _pendingWriteScope;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    _paymentsCancel?.cancel();
    _receiptCancel?.cancel();
    return super.close();
  }

  Future<void> _onScopeLoad(AccountantTuitionScopeLoadEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionStarted(:final month) => _startMonthLoad(emit, month ?? state.month, loadClassrooms: true),
      AccountantTuitionMonthChanged(:final month) => _startMonthLoad(emit, month, clearPreview: true),
    };
  }

  Future<void> _hydratePendingMarkerOnce(Emitter<AccountantTuitionState> emit) async {
    if (_hydratedMarker) return;
    _hydratedMarker = true;
    final tracker = _pendingTracker;
    if (tracker == null || state.pendingPayment != null || state.restoredPendingMarker != null) return;
    final marker = await tracker.read(PendingWriteDomain.tuition);
    if (marker == null || emit.isDone) return;
    emit(
      state.copyWith(
        restoredPendingMarker: marker,
        restoredMarkerReadSucceeded: false,
        writeRecoveryFailure: state.writeRecoveryFailure ?? const TimeoutFailure(isMutation: true),
      ),
    );
  }

  Future<void> _startMonthLoad(
    Emitter<AccountantTuitionState> emit,
    AccountingMonth month, {
    bool loadClassrooms = false,
    bool clearPreview = false,
  }) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final clearMonthData = clearPreview || month != state.month;
    emit(
      state.copyWith(
        month: month,
        status: LoadStatus.loading,
        clearPeriodInfo: clearMonthData,
        invoices: clearMonthData ? const [] : null,
        invoicePage: clearMonthData ? 1 : null,
        invoiceTotalPages: clearMonthData ? 1 : null,
        invoiceTotal: clearMonthData ? 0 : null,
        loadingMoreInvoices: clearMonthData ? false : null,
        clearDebtReport: clearMonthData,
        feeSchedules: clearMonthData ? const [] : null,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
        clearBulkPreview: clearPreview,
      ),
    );
    await _loadAll(emit, month: month, loadClassrooms: loadClassrooms);
  }

  Future<void> _onRefreshed(AccountantTuitionRefreshed event, Emitter<AccountantTuitionState> emit) async {
    if (_writeInFlight) return;
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final pending = state.pendingPayment;
    final restored = state.restoredPendingMarker;
    final verifyInvoiceId =
        pending?.invoiceId ??
        (restored?.operationKind == 'record_payment' && restored!.targetId.isNotEmpty ? restored.targetId : null);
    if (verifyInvoiceId != null && !event.loadMoreInvoices) {
      await _onPaymentsLoaded(AccountantTuitionPaymentsLoaded(verifyInvoiceId), emit);
      if (emit.isDone) return;
    }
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
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onClassroomChanged(AccountantTuitionClassroomChanged e, Emitter<AccountantTuitionState> emit) async {
    final changed = e.classroomId != state.classroomFilter;
    emit(
      state.copyWith(
        classroomFilter: e.classroomId,
        clearClassroomFilter: e.classroomId == null,
        invoices: changed ? const [] : null,
        invoicePage: changed ? 1 : null,
        invoiceTotalPages: changed ? 1 : null,
        invoiceTotal: changed ? 0 : null,
        loadingMoreInvoices: changed ? false : null,
        clearDebtReport: changed,
        status: changed || !state.status.hasContent ? LoadStatus.loading : LoadStatus.refreshing,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onInvoiceFilterChanged(
    AccountantTuitionInvoiceFilterEvent event,
    Emitter<AccountantTuitionState> emit,
  ) async {
    _loadCancel?.cancel();
    final nextState = switch (event) {
      AccountantTuitionStatusFilterChanged(:final statusFilter) => state.copyWith(
        statusFilter: statusFilter,
        clearStatusFilter: statusFilter == null,
        invoicePage: 1,
        loadingMoreInvoices: false,
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
      ),
      AccountantTuitionSearchChanged(:final query) => state.copyWith(
        searchQuery: query,
        invoicePage: 1,
        loadingMoreInvoices: false,
      ),
    };
    emit(nextState);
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
    final requestedScope = (month: month, classroomId: state.classroomFilter);
    final pendingPayment = state.pendingPayment;
    final recoveryAtRequest = state.writeRecoveryFailure;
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
    if (emit.isDone || c.isCancelled) return;

    final (periodRes, classRes, invRes, debtRes, schedRes, refundRes) = futures;
    final failures = [
      periodRes.failureOrNull,
      classRes.failureOrNull,
      invRes.failureOrNull,
      debtRes.failureOrNull,
      schedRes.failureOrNull,
      refundRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!invRes.isSuccess && !debtRes.isSuccess && !schedRes.isSuccess && !refundRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: invRes.failureOrNull ?? debtRes.failureOrNull ?? schedRes.failureOrNull ?? refundRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }

    // GET danh sách thu không chứng minh khoản thu timeout đã hoàn tất.
    // Với khoản thu, giữ payload/key và chỉ cho phép người dùng gửi lại đúng
    // yêu cầu cũ theo hợp đồng Idempotency-Key hiện có sau GET đúng hóa đơn.
    final restoredAtRequest = state.restoredPendingMarker;
    var clearRestored = false;
    bool? nextRestoredReadOk;
    if (restoredAtRequest != null && identical(restoredAtRequest, state.restoredPendingMarker)) {
      final sameMonth = restoredAtRequest.scopeKey.isEmpty || restoredAtRequest.scopeKey == month.monthKey;
      final refundVerified =
          restoredAtRequest.operationKind == 'pay_refund' &&
          restoredAtRequest.targetId.isNotEmpty &&
          (refundRes.valueOrNull?.any((r) => r.id == restoredAtRequest.targetId && r.status == 'paid') ?? false);
      if (sameMonth && refundVerified && !restoredAtRequest.storageCorrupted) {
        await _pendingTracker?.clear(PendingWriteDomain.tuition);
        if (emit.isDone || c.isCancelled) return;
        clearRestored = true;
        nextRestoredReadOk = false;
      } else if (sameMonth &&
          failures.isEmpty &&
          !restoredAtRequest.storageCorrupted &&
          restoredAtRequest.operationKind != 'record_payment') {
        nextRestoredReadOk = true;
      }
    }

    final reconciled =
        clearRestored ||
        (pendingPayment == null &&
            restoredAtRequest == null &&
            recoveryAtRequest != null &&
            identical(recoveryAtRequest, state.writeRecoveryFailure) &&
            failures.isEmpty &&
            _pendingWriteScope == requestedScope);
    if (reconciled) _pendingWriteScope = null;

    final pageData = invRes.valueOrNull;
    final rawInvoices = invRes.isSuccess ? (pageData?.items ?? const <AccountantInvoice>[]) : state.invoices;
    final filtered = state.statusFilter == 'overdue'
        ? rawInvoices.where((inv) => inv.isOverdue()).toList(growable: false)
        : rawInvoices;
    final partial = failures.firstOrNull;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        periodInfo: periodRes.valueOrNull,
        clearPeriodInfo: !periodRes.isSuccess,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        invoices: filtered,
        invoicePage: invRes.isSuccess ? (pageData?.page ?? 1) : state.invoicePage,
        invoiceTotalPages: invRes.isSuccess ? (pageData?.totalPages ?? 1) : state.invoiceTotalPages,
        invoiceTotal: invRes.isSuccess ? (pageData?.total ?? filtered.length) : state.invoiceTotal,
        loadingMoreInvoices: false,
        debtReport: debtRes.valueOrNull,
        clearDebtReport: !debtRes.isSuccess,
        feeSchedules: schedRes.valueOrNull ?? state.feeSchedules,
        refundRequests: refundRes.valueOrNull ?? state.refundRequests,
        lastUpdated: DateTime.now(),
        clearFailure: true,
        clearWriteRecoveryFailure: reconciled,
        clearPendingPayment: reconciled && pendingPayment == null,
        clearRestoredPendingMarker: clearRestored,
        restoredMarkerReadSucceeded: nextRestoredReadOk,
        partialFailure: partial,
        clearPartialFailure: partial == null,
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
    if (c.isCancelled || res.failureOrNull is CancelledFailure) {
      if (state.loadingMoreInvoices) emit(state.copyWith(loadingMoreInvoices: false));
      return;
    }
    res.fold(
      (f) {
        emit(state.copyWith(status: LoadStatus.success, loadingMoreInvoices: false, partialFailure: f));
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

  Future<void> _runOk<T>(
    Emitter<AccountantTuitionState> emit,
    Future<Result<T>> Function() action,
    String msg, {
    RecordPaymentInput? paymentInput,
    String operationKind = 'tuition_write',
    String targetId = '',
    String idempotencyKey = '',
    bool replayPending = false,
  }) {
    return _runMutation(
      emit,
      () async => (await action()).map((_) => msg),
      paymentInput: paymentInput,
      operationKind: operationKind,
      targetId: targetId,
      idempotencyKey: idempotencyKey,
      replayPending: replayPending,
    );
  }

  Future<void> _runMutation(
    Emitter<AccountantTuitionState> emit,
    Future<Result<String>> Function() action, {
    bool clearPreview = false,
    RecordPaymentInput? paymentInput,
    String operationKind = 'tuition_write',
    String targetId = '',
    String idempotencyKey = '',
    bool replayPending = false,
  }) async {
    final allowedReplay =
        replayPending &&
        paymentInput != null &&
        identical(paymentInput, state.pendingPayment) &&
        state.pendingPaymentReadSucceeded &&
        paymentInput.idempotencyKey?.trim().isNotEmpty == true;
    if (_writeInFlight || (!state.canMutate && !allowedReplay)) return;
    _writeInFlight = true;
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    _pendingWriteScope = (month: state.month, classroomId: state.classroomFilter);
    await _pendingTracker?.record(
      domain: PendingWriteDomain.tuition,
      operationKind: paymentInput != null ? 'record_payment' : operationKind,
      targetId: paymentInput?.invoiceId ?? targetId,
      scopeKey: state.month.monthKey,
      idempotencyKey: paymentInput?.idempotencyKey ?? idempotencyKey,
    );
    if (emit.isDone) {
      _writeInFlight = false;
      return;
    }
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        pendingPayment: paymentInput,
        pendingPaymentReadSucceeded: false,
        clearPendingPayment: paymentInput == null,
        clearFeedback: true,
      ),
    );
    try {
      final res = await action();
      if (emit.isDone) return;
      await res.fold(
        (f) async {
          final isUnknown = f is TimeoutFailure || f is NetworkFailure || f is MalformedResponseFailure;
          final isRecovery = isUnknown || f is ConflictFailure;
          if (!isUnknown) {
            await _pendingTracker?.clear(PendingWriteDomain.tuition);
          }
          if (!isRecovery) _pendingWriteScope = null;
          if (emit.isDone) return;
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.failure,
              submitFailure: f,
              writeRecoveryFailure: isRecovery ? f : null,
              clearWriteRecoveryFailure: !isRecovery,
              clearPendingPayment: !isUnknown,
            ),
          );
        },
        (msg) async {
          _pendingWriteScope = null;
          await _pendingTracker?.clear(PendingWriteDomain.tuition);
          if (emit.isDone) return;
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.success,
              feedbackMessage: msg,
              clearBulkPreview: clearPreview,
              clearPendingPayment: true,
              clearRestoredPendingMarker: true,
              clearWriteRecoveryFailure: true,
              pendingPaymentReadSucceeded: false,
              restoredMarkerReadSucceeded: false,
            ),
          );
          await _loadAll(emit, month: state.month);
          if (emit.isDone) return;
          emit(state.copyWith(submitStatus: SubmitStatus.idle));
        },
      );
    } finally {
      _writeInFlight = false;
    }
  }

  Future<void> _onBulkPreviewed(AccountantTuitionBulkPreviewed event, Emitter<AccountantTuitionState> emit) async {
    if (!state.canMutate || _writeInFlight) return;
    final requestedPeriod = event.input.period;
    emit(state.copyWith(bulkPreviewLoading: true, clearSubmitFailure: true));
    final res = await _repo.previewBulkTuition(event.input);
    if (emit.isDone || requestedPeriod != state.month.periodKey) return;
    res.fold(
      (f) => emit(state.copyWith(bulkPreviewLoading: false, partialFailure: f)),
      (preview) => emit(state.copyWith(bulkPreviewLoading: false, bulkPreview: preview)),
    );
  }

  Future<void> _onInvoiceWrite(AccountantTuitionInvoiceWriteEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionRestoredMarkerReconciled() => () async {
        if (_writeInFlight || state.restoredPendingMarker == null || !state.restoredMarkerReadSucceeded) return;
        await _pendingTracker?.clear(PendingWriteDomain.tuition);
        if (emit.isDone) return;
        emit(
          state.copyWith(
            clearRestoredPendingMarker: true,
            restoredMarkerReadSucceeded: false,
            clearWriteRecoveryFailure: state.pendingPayment == null,
            clearSubmitFailure: true,
          ),
        );
      }(),
      AccountantTuitionPendingPaymentRetried() =>
        state.pendingPayment == null
            ? Future<void>.value()
            : _runOk(
                emit,
                () => _repo.recordPayment(state.pendingPayment!),
                PureL10n.pAcctPaymentRecordedSuccess(),
                paymentInput: state.pendingPayment,
                replayPending: true,
              ),
      AccountantTuitionPaymentRecorded(:final input) => _runOk(
        emit,
        () => _repo.recordPayment(input),
        PureL10n.pAcctPaymentRecordedSuccess(),
        paymentInput: input,
      ),
      AccountantTuitionAdjusted(:final input) => _runOk(
        emit,
        () => _repo.adjustInvoice(input),
        PureL10n.pAcctInvoiceAdjustedSuccess(),
      ),
      AccountantTuitionBulkCreated(:final input) => _runMutation(
        emit,
        () => _repo.createBulkTuition(input),
        clearPreview: true,
      ),
      AccountantTuitionDebtReminded(:final overdueOnly) => _runMutation(
        emit,
        () async => (await _repo.sendDebtReminders(
          periodKey: state.month.periodKey,
          classroomId: state.classroomFilter,
          overdueOnly: overdueOnly,
        )).map((r) => r.message),
      ),
    };
  }

  Future<void> _onFeeScheduleWrite(AccountantTuitionFeeScheduleWriteEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionFeeScheduleSaved(:final input) => _runOk(
        emit,
        () => _repo.saveFeeSchedule(input),
        PureL10n.pAcctFeeScheduleSavedSuccess(),
      ),
      AccountantTuitionFeeScheduleDeleted(:final scheduleId) => _runOk(
        emit,
        () => _repo.deleteFeeSchedule(scheduleId),
        PureL10n.pAcctFeeScheduleDeletedSuccess(),
      ),
    };
  }

  Future<void> _onRefundWrite(AccountantTuitionRefundWriteEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionRefundCreated(:final input) => _runOk(
        emit,
        () => _repo.createRefundRequest(input),
        PureL10n.pAcctRefundCreatedSuccess(),
      ),
      AccountantTuitionRefundPaid(:final input) => _runOk(
        emit,
        () => _repo.payRefundRequest(input),
        PureL10n.pAcctRefundPaidSuccess(),
        operationKind: 'pay_refund',
        targetId: input.refundId,
        idempotencyKey: input.idempotencyKey ?? '',
      ),
    };
  }

  Future<void> _onPaymentsLoaded(AccountantTuitionPaymentsLoaded event, Emitter<AccountantTuitionState> emit) async {
    if (_writeInFlight) return;
    final pending = state.pendingPayment;
    final restored = state.restoredPendingMarker;
    final verifyingPending = pending != null && pending.invoiceId == event.invoiceId;
    final verifyingRestored =
        restored != null &&
        !restored.storageCorrupted &&
        restored.operationKind == 'record_payment' &&
        restored.targetId == event.invoiceId;
    emit(
      state.copyWith(
        paymentsStatus: LoadStatus.loading,
        invoicePayments: const [],
        clearReceipt: true,
        pendingPaymentReadSucceeded: verifyingPending ? false : null,
        restoredMarkerReadSucceeded: verifyingRestored ? false : null,
      ),
    );
    _paymentsCancel?.cancel();
    final c = _paymentsCancel = Cancellation();
    final res = await _repo.getInvoicePayments(event.invoiceId, cancellation: c);
    if (emit.isDone || c.isCancelled || res.failureOrNull is CancelledFailure) return;
    res.fold((f) => emit(state.copyWith(paymentsStatus: LoadStatus.failure, submitFailure: f)), (items) {
      final scopeMatches = items.every((item) => item.invoiceId == event.invoiceId && item.id.isNotEmpty);
      emit(
        state.copyWith(
          paymentsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          invoicePayments: items,
          pendingPaymentReadSucceeded: verifyingPending && identical(pending, state.pendingPayment)
              ? scopeMatches
              : null,
          restoredMarkerReadSucceeded: verifyingRestored && identical(restored, state.restoredPendingMarker)
              ? scopeMatches
              : null,
        ),
      );
    });
  }

  Future<void> _onReceiptLoaded(AccountantTuitionReceiptLoaded event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(receiptStatus: LoadStatus.loading, clearReceipt: true));
    _receiptCancel?.cancel();
    final c = _receiptCancel = Cancellation();
    final res = await _repo.getPaymentReceipt(event.paymentId, cancellation: c);
    if (emit.isDone || c.isCancelled || res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(receiptStatus: LoadStatus.failure, submitFailure: f)),
      (receipt) => emit(state.copyWith(receiptStatus: LoadStatus.success, selectedReceipt: receipt)),
    );
  }
}
