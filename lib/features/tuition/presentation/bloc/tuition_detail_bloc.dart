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
    final (invoiceId, rawInitialInvoice, studentId, isRefresh) = switch (event) {
      TuitionDetailStarted(:final invoiceId, :final initialInvoice, :final studentId) => (
        invoiceId,
        initialInvoice,
        studentId ?? initialInvoice?.studentId,
        false,
      ),
      TuitionDetailRefreshed() => (state.invoiceId, state.invoice, state.studentId, true),
    };
    if (invoiceId.isEmpty) return;

    // SECURITY (`PHX-10`): Không chấp nhận `initialInvoice` thuộc học sinh khác với `studentId` đang chọn.
    final initialInvoice =
        (studentId != null &&
            studentId.isNotEmpty &&
            rawInitialInvoice != null &&
            rawInitialInvoice.studentId != studentId)
        ? null
        : rawInitialInvoice;

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final hasInvoice = initialInvoice != null;

    emit(
      TuitionDetailState(
        status: hasInvoice ? (isRefresh ? LoadStatus.refreshing : LoadStatus.success) : LoadStatus.loading,
        invoiceId: invoiceId,
        studentId: studentId,
        invoice: initialInvoice,
        paymentsStatus: state.paymentsStatus.hasContent && isRefresh ? LoadStatus.refreshing : LoadStatus.loading,
        payments: isRefresh ? state.payments : const [],
        adjustmentsStatus: state.adjustmentsStatus.hasContent && isRefresh ? LoadStatus.refreshing : LoadStatus.loading,
        adjustments: isRefresh ? state.adjustments : const [],
        lastUpdated: isRefresh ? state.lastUpdated : null,
      ),
    );

    TuitionInvoice? resolvedInvoice = initialInvoice;
    Failure? invoiceFailure;

    // Fallback tải danh sách hóa đơn của con đang chọn khi không có `state.extra` hoặc khi refresh.
    if ((!hasInvoice || isRefresh) && studentId != null && studentId.isNotEmpty) {
      final invResult = await _getInvoices(studentId, cancellation: cancellation);
      if (emit.isDone || cancellation.isCancelled) return;
      invResult.fold(
        (f) {
          if (f is! CancelledFailure) invoiceFailure = f;
        },
        (list) {
          TuitionInvoice? matched;
          for (final inv in list) {
            if (inv.id == invoiceId) {
              matched = inv;
              break;
            }
          }
          resolvedInvoice = matched;
          if (matched == null) invoiceFailure = const NotFoundFailure();
        },
      );
    } else if (!hasInvoice) {
      invoiceFailure = const NotFoundFailure();
    }

    if (resolvedInvoice == null) {
      emit(
        TuitionDetailState(
          status: LoadStatus.failure,
          invoiceId: invoiceId,
          studentId: studentId,
          failure: invoiceFailure ?? const NotFoundFailure(),
        ),
      );
      return;
    }

    final (paymentsRes, adjustmentsRes) = await (
      _getPayments(invoiceId, cancellation: cancellation),
      _getAdjustments(invoiceId, cancellation: cancellation),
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
        invoiceId: invoiceId,
        studentId: studentId ?? resolvedInvoice!.studentId,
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

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
