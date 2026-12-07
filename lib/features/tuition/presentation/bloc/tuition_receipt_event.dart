part of 'tuition_receipt_bloc.dart';

sealed class TuitionReceiptEvent extends Equatable {
  const TuitionReceiptEvent();

  @override
  List<Object?> get props => [];
}

final class TuitionReceiptStarted extends TuitionReceiptEvent {
  const TuitionReceiptStarted(this.paymentId, {this.expectedInvoiceId});

  final String paymentId;
  final String? expectedInvoiceId;

  @override
  List<Object?> get props => [paymentId, expectedInvoiceId];
}
