import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/tuition_entities.dart';
import '../../domain/usecases/tuition_usecases.dart';

part 'tuition_detail_event.dart';
part 'tuition_detail_state.dart';

/// Điều phối tải chi tiết hóa đơn, lịch sử thanh toán và điều chỉnh học phí.
class TuitionDetailBloc extends Bloc<TuitionDetailEvent, TuitionDetailState> {
  TuitionDetailBloc({
    required GetStudentInvoices getStudentInvoices,
    required GetInvoicePayments getInvoicePayments,
    required GetInvoiceAdjustments getInvoiceAdjustments,
    DateTime Function()? clock,
  }) : _getInvoices = getStudentInvoices,
       _getPayments = getInvoicePayments,
       _getAdjustments = getInvoiceAdjustments,
       _clock = clock ?? DateTime.now,
       super(const TuitionDetailState()) {
    on<TuitionDetailEvent>(_onEvent, transformer: restartable());
  }

  final GetStudentInvoices _getInvoices;
  final GetInvoicePayments _getPayments;
  final GetInvoiceAdjustments _getAdjustments;
  final DateTime Function() _clock;
  Cancellation? _cancellation;

  Future<void> _onEvent(TuitionDetailEvent event, Emitter<TuitionDetailState> emit) async {
    final (rawInvoiceId, rawInitialInvoice, rawStudentId, candidateIds, revalidateInitial, isRefresh) = switch (event) {
      TuitionDetailStarted(
        :final invoiceId,
        :final initialInvoice,
        :final studentId,
        :final candidateStudentIds,
        :final revalidateInitial,
      ) =>
        (
          invoiceId.trim(),
          initialInvoice,
          (studentId ?? initialInvoice?.studentId)?.trim(),
          candidateStudentIds,
          revalidateInitial,
          false,
        ),
      TuitionDetailRefreshed() => (
        state.invoiceId.trim(),
        state.invoice,
        state.studentId?.trim(),
        const <String>[],
        true,
        true,
      ),
    };
    if (rawInvoiceId.isEmpty) return;

    // SECURITY (`AUD-03` & `PHX-10`): Route extra không đủ quyền tự thân — chỉ dùng `initialInvoice`
    // khi có đủ `id == invoiceId`, `studentId` không rỗng và khớp phạm vi học sinh đã xác minh.
    final initialMatchesScope =
        rawInitialInvoice != null &&
        rawInitialInvoice.id.trim() == rawInvoiceId &&
        rawInitialInvoice.studentId.trim().isNotEmpty &&
        (rawStudentId != null && rawStudentId.isNotEmpty && rawInitialInvoice.studentId.trim() == rawStudentId) &&
        (candidateIds.isEmpty || candidateIds.contains(rawInitialInvoice.studentId.trim()));
    final initialInvoice = initialMatchesScope ? rawInitialInvoice : null;

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final hasInvoice = initialInvoice != null;

    emit(
      TuitionDetailState(
        status: hasInvoice ? (isRefresh ? LoadStatus.refreshing : LoadStatus.success) : LoadStatus.loading,
        invoiceId: rawInvoiceId,
        studentId: rawStudentId,
        invoice: initialInvoice,
        paymentsStatus: state.paymentsStatus.hasContent && isRefresh ? LoadStatus.refreshing : LoadStatus.loading,
        payments: isRefresh ? state.payments : const [],
        adjustmentsStatus: state.adjustmentsStatus.hasContent && isRefresh ? LoadStatus.refreshing : LoadStatus.loading,
        adjustments: isRefresh ? state.adjustments : const [],
        lastUpdated: isRefresh ? state.lastUpdated : null,
      ),
    );

    TuitionInvoice? resolvedInvoice = initialInvoice;
    var resolvedStudentId = rawStudentId;
    Failure? invoiceFailure;

    final orderedStudentIds = <String>[
      if (rawStudentId != null && rawStudentId.isNotEmpty) rawStudentId,
      for (final id in candidateIds)
        if (id.trim().isNotEmpty && id.trim() != rawStudentId) id.trim(),
    ];

    if ((!hasInvoice || isRefresh || revalidateInitial) && orderedStudentIds.isNotEmpty) {
      final lookup = await _findMatchingInvoice(
        rawInvoiceId: rawInvoiceId,
        orderedStudentIds: orderedStudentIds,
        cancellation: cancellation,
        emit: emit,
      );
      if (lookup == null) return;
      if (lookup.matched != null) {
        resolvedInvoice = lookup.matched;
        resolvedStudentId = lookup.matched!.studentId;
      } else if (!hasInvoice || isRefresh) {
        resolvedInvoice = null;
        invoiceFailure = lookup.failure ?? const NotFoundFailure();
      } else {
        invoiceFailure = lookup.failure;
      }
    } else if (!hasInvoice) {
      invoiceFailure = const NotFoundFailure();
    }

    if (resolvedInvoice == null) {
      emit(
        TuitionDetailState(
          status: LoadStatus.failure,
          invoiceId: rawInvoiceId,
          studentId: resolvedStudentId,
          failure: invoiceFailure ?? const NotFoundFailure(),
        ),
      );
      return;
    }

    final (paymentsRes, adjustmentsRes) = await (
      _getPayments(rawInvoiceId, cancellation: cancellation),
      _getAdjustments(rawInvoiceId, cancellation: cancellation),
    ).wait;
    if (emit.isDone || cancellation.isCancelled) return;

    final (paymentsStatus, payments, paymentsFailure) = paymentsRes.fold(
      (f) => f is CancelledFailure
          ? (state.paymentsStatus, state.payments, state.paymentsFailure)
          : (
              isRefresh && state.payments.isNotEmpty ? LoadStatus.success : LoadStatus.failure,
              isRefresh ? state.payments : const <TuitionPayment>[],
              f,
            ),
      (list) => (list.isEmpty ? LoadStatus.empty : LoadStatus.success, list, null),
    );

    final (adjustmentsStatus, adjustments, adjustmentsFailure) = adjustmentsRes.fold(
      (f) => f is CancelledFailure
          ? (state.adjustmentsStatus, state.adjustments, state.adjustmentsFailure)
          : (
              isRefresh && state.adjustments.isNotEmpty ? LoadStatus.success : LoadStatus.failure,
              isRefresh ? state.adjustments : const <TuitionAdjustment>[],
              f,
            ),
      (list) => (list.isEmpty ? LoadStatus.empty : LoadStatus.success, list, null),
    );

    final allHealthy = invoiceFailure == null && paymentsFailure == null && adjustmentsFailure == null;
    emit(
      TuitionDetailState(
        status: LoadStatus.success,
        invoiceId: rawInvoiceId,
        studentId: resolvedStudentId ?? resolvedInvoice.studentId,
        invoice: resolvedInvoice,
        failure: invoiceFailure,
        paymentsStatus: paymentsStatus,
        payments: payments,
        paymentsFailure: paymentsFailure,
        adjustmentsStatus: adjustmentsStatus,
        adjustments: adjustments,
        adjustmentsFailure: adjustmentsFailure,
        lastUpdated: allHealthy ? _clock() : state.lastUpdated,
      ),
    );
  }

  Future<({TuitionInvoice? matched, Failure? failure})?> _findMatchingInvoice({
    required String rawInvoiceId,
    required List<String> orderedStudentIds,
    required Cancellation cancellation,
    required Emitter<TuitionDetailState> emit,
  }) async {
    Failure? firstFailure;
    for (final candidateStudentId in orderedStudentIds) {
      final invResult = await _getInvoices(candidateStudentId, cancellation: cancellation);
      if (emit.isDone || cancellation.isCancelled) return null;
      final failure = invResult.failureOrNull;
      if (failure != null) {
        if (failure is! CancelledFailure) {
          firstFailure ??= failure;
          if (orderedStudentIds.length == 1) break;
        }
        continue;
      }
      final list = invResult.valueOrNull ?? const <TuitionInvoice>[];
      final hit = list.where((inv) => inv.id == rawInvoiceId).firstOrNull;
      if (hit != null) return (matched: hit, failure: null);
    }
    return (matched: null, failure: firstFailure);
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
