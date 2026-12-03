import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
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
    on<AccountantTuitionStarted>(_onStarted, transformer: restartable());
    on<AccountantTuitionMonthChanged>(_onMonthChanged, transformer: restartable());
    on<AccountantTuitionSegmentChanged>(_onSegmentChanged);
    on<AccountantTuitionRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantTuitionClassroomChanged>(_onClassroomChanged, transformer: restartable());
    on<AccountantTuitionStatusFilterChanged>(_onStatusFilterChanged, transformer: restartable());
    on<AccountantTuitionSearchChanged>(_onSearchChanged, transformer: restartable());
    on<AccountantTuitionPaymentRecorded>(_onPaymentRecorded, transformer: droppable());
    on<AccountantTuitionAdjusted>(_onAdjusted, transformer: droppable());
    on<AccountantTuitionBulkPreviewed>(_onBulkPreviewed, transformer: restartable());
    on<AccountantTuitionBulkCreated>(_onBulkCreated, transformer: droppable());
    on<AccountantTuitionBulkPreviewCleared>(_onBulkPreviewCleared);
    on<AccountantTuitionDebtReminded>(_onDebtReminded, transformer: droppable());
    on<AccountantTuitionFeeScheduleSaved>(_onFeeScheduleSaved, transformer: droppable());
    on<AccountantTuitionFeeScheduleDeleted>(_onFeeScheduleDeleted, transformer: droppable());
    on<AccountantTuitionRefundCreated>(_onRefundCreated, transformer: droppable());
    on<AccountantTuitionRefundPaid>(_onRefundPaid, transformer: droppable());
    on<AccountantTuitionPaymentsLoaded>(_onPaymentsLoaded, transformer: restartable());
    on<AccountantTuitionReceiptLoaded>(_onReceiptLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _repo;

  Future<void> _onStarted(AccountantTuitionStarted event, Emitter<AccountantTuitionState> emit) async {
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
    await _loadAll(emit, month: target, loadClassrooms: true);
  }

  Future<void> _onMonthChanged(AccountantTuitionMonthChanged event, Emitter<AccountantTuitionState> emit) async {
    emit(
      state.copyWith(
        month: event.month,
        status: LoadStatus.loading,
        clearFailure: true,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearBulkPreview: true,
      ),
    );
    await _loadAll(emit, month: event.month);
  }

  void _onSegmentChanged(AccountantTuitionSegmentChanged event, Emitter<AccountantTuitionState> emit) {
    emit(state.copyWith(segment: event.segment));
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

  Future<void> _onClassroomChanged(
    AccountantTuitionClassroomChanged event,
    Emitter<AccountantTuitionState> emit,
  ) async {
    emit(
      state.copyWith(
        classroomFilter: event.classroomId,
        clearClassroomFilter: event.classroomId == null,
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onStatusFilterChanged(
    AccountantTuitionStatusFilterChanged event,
    Emitter<AccountantTuitionState> emit,
  ) async {
    emit(
      state.copyWith(
        statusFilter: event.statusFilter,
        clearStatusFilter: event.statusFilter == null,
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
      ),
    );
    await _loadInvoicesOnly(emit);
  }

  Future<void> _onSearchChanged(AccountantTuitionSearchChanged event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(searchQuery: event.query));
    await _loadInvoicesOnly(emit);
  }

  Future<void> _loadAll(
    Emitter<AccountantTuitionState> emit, {
    required AccountingMonth month,
    bool loadClassrooms = false,
  }) async {
    final c = Cancellation();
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
    final c = Cancellation();
    final apiStatus = state.statusFilter == 'overdue' ? null : state.statusFilter;
    final res = await _repo.getInvoices(
      periodKey: state.month.periodKey,
      classroomId: state.classroomFilter,
      status: apiStatus,
      search: state.searchQuery,
      page: page,
      cancellation: c,
    );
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
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _onPaymentRecorded(AccountantTuitionPaymentRecorded event, Emitter<AccountantTuitionState> emit) =>
      _runMutation(
        emit,
        () async => (await _repo.recordPayment(event.input)).map((_) => 'Đã ghi nhận thanh toán học phí'),
      );

  Future<void> _onAdjusted(AccountantTuitionAdjusted event, Emitter<AccountantTuitionState> emit) => _runMutation(
    emit,
    () async => (await _repo.adjustInvoice(event.input)).map((_) => 'Đã điều chỉnh hóa đơn và cập nhật công nợ'),
  );

  Future<void> _onBulkPreviewed(AccountantTuitionBulkPreviewed event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(bulkPreviewLoading: true, clearSubmitFailure: true));
    final res = await _repo.previewBulkTuition(event.input);
    res.fold(
      (f) => emit(state.copyWith(bulkPreviewLoading: false, submitStatus: SubmitStatus.failure, submitFailure: f)),
      (preview) => emit(state.copyWith(bulkPreviewLoading: false, bulkPreview: preview)),
    );
  }

  Future<void> _onBulkCreated(AccountantTuitionBulkCreated event, Emitter<AccountantTuitionState> emit) =>
      _runMutation(emit, () => _repo.createBulkTuition(event.input), clearPreview: true);

  void _onBulkPreviewCleared(AccountantTuitionBulkPreviewCleared event, Emitter<AccountantTuitionState> emit) {
    emit(state.copyWith(clearBulkPreview: true));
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

  Future<void> _onFeeScheduleSaved(AccountantTuitionFeeScheduleSaved event, Emitter<AccountantTuitionState> emit) =>
      _runMutation(emit, () async => (await _repo.saveFeeSchedule(event.input)).map((_) => 'Đã lưu mức thu biểu phí'));

  Future<void> _onFeeScheduleDeleted(AccountantTuitionFeeScheduleDeleted event, Emitter<AccountantTuitionState> emit) =>
      _runMutation(
        emit,
        () async => (await _repo.deleteFeeSchedule(event.scheduleId)).map((_) => 'Đã xóa biểu phí mẫu'),
      );

  Future<void> _onRefundCreated(AccountantTuitionRefundCreated event, Emitter<AccountantTuitionState> emit) =>
      _runMutation(
        emit,
        () async => (await _repo.createRefundRequest(event.input)).map((_) => 'Đã gửi yêu cầu hoàn học phí chờ duyệt'),
      );

  Future<void> _onRefundPaid(AccountantTuitionRefundPaid event, Emitter<AccountantTuitionState> emit) => _runMutation(
    emit,
    () async => (await _repo.payRefundRequest(event.input)).map((_) => 'Đã ghi chi hoàn học phí vào sổ'),
  );

  Future<void> _onPaymentsLoaded(AccountantTuitionPaymentsLoaded event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(paymentsStatus: LoadStatus.loading, invoicePayments: const [], clearReceipt: true));
    final res = await _repo.getInvoicePayments(event.invoiceId);
    res.fold(
      (f) => emit(state.copyWith(paymentsStatus: LoadStatus.failure, submitFailure: f)),
      (items) => emit(
        state.copyWith(paymentsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success, invoicePayments: items),
      ),
    );
  }

  Future<void> _onReceiptLoaded(AccountantTuitionReceiptLoaded event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(receiptStatus: LoadStatus.loading, clearReceipt: true));
    final res = await _repo.getPaymentReceipt(event.paymentId);
    res.fold(
      (f) => emit(state.copyWith(receiptStatus: LoadStatus.failure, submitFailure: f)),
      (receipt) => emit(state.copyWith(receiptStatus: LoadStatus.success, selectedReceipt: receipt)),
    );
  }
}
