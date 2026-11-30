part of 'tuition_receipt_bloc.dart';

final class TuitionReceiptState extends Equatable {
  const TuitionReceiptState({this.status = LoadStatus.initial, this.paymentId = '', this.receipt, this.failure});

  final LoadStatus status;
  final String paymentId;
  final TuitionReceipt? receipt;
  final Failure? failure;

  @override
  List<Object?> get props => [status, paymentId, receipt, failure];
}
