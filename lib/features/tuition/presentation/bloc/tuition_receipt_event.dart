part of 'tuition_receipt_bloc.dart';

sealed class TuitionReceiptEvent extends Equatable {
  const TuitionReceiptEvent();

  @override
  List<Object?> get props => [];
}

final class TuitionReceiptStarted extends TuitionReceiptEvent {
  const TuitionReceiptStarted(this.paymentId);

  final String paymentId;

  @override
  List<Object?> get props => [paymentId];
}
