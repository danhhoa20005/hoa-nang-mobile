import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/tuition_entities.dart';
import '../../domain/usecases/tuition_usecases.dart';

part 'tuition_receipt_event.dart';
part 'tuition_receipt_state.dart';

/// Tải chi tiết biên lai thu tiền (`GET /finance/receipt/:paymentId`) cho bottom sheet.
class TuitionReceiptBloc extends Bloc<TuitionReceiptEvent, TuitionReceiptState> {
  TuitionReceiptBloc(this._getReceipt) : super(const TuitionReceiptState()) {
    on<TuitionReceiptStarted>(_onStarted, transformer: restartable());
  }

  final GetPaymentReceipt _getReceipt;
  Cancellation? _cancellation;

  Future<void> _onStarted(TuitionReceiptStarted event, Emitter<TuitionReceiptState> emit) async {
    if (event.paymentId.isEmpty) return;
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    emit(TuitionReceiptState(status: LoadStatus.loading, paymentId: event.paymentId));
    final result = await _getReceipt(event.paymentId, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(TuitionReceiptState(status: LoadStatus.failure, paymentId: event.paymentId, failure: failure));
      },
      (receipt) {
        final expectedInv = event.expectedInvoiceId?.trim();
        if (expectedInv != null &&
            expectedInv.isNotEmpty &&
            receipt.invoiceId.isNotEmpty &&
            receipt.invoiceId != expectedInv) {
          emit(
            TuitionReceiptState(
              status: LoadStatus.failure,
              paymentId: event.paymentId,
              failure: const ForbiddenFailure(code: 'INVOICE_SCOPE_MISMATCH'),
            ),
          );
          return;
        }
        emit(TuitionReceiptState(status: LoadStatus.success, paymentId: event.paymentId, receipt: receipt));
      },
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
