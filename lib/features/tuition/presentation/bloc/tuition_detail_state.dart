part of 'tuition_detail_bloc.dart';

final class TuitionDetailState extends Equatable {
  const TuitionDetailState({
    this.status = LoadStatus.initial,
    this.invoiceId = '',
    this.studentId,
    this.invoice,
    this.failure,
    this.paymentsStatus = LoadStatus.initial,
    this.payments = const [],
    this.paymentsFailure,
    this.adjustmentsStatus = LoadStatus.initial,
    this.adjustments = const [],
    this.adjustmentsFailure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String invoiceId;
  final String? studentId;
  final TuitionInvoice? invoice;
  final Failure? failure;
  final LoadStatus paymentsStatus;
  final List<TuitionPayment> payments;
  final Failure? paymentsFailure;
  final LoadStatus adjustmentsStatus;
  final List<TuitionAdjustment> adjustments;
  final Failure? adjustmentsFailure;
  final DateTime? lastUpdated;

  bool get isBusy => status.isBusy || paymentsStatus.isBusy || adjustmentsStatus.isBusy;

  TuitionDetailState copyWith({
    LoadStatus? status,
    TuitionInvoice? invoice,
    Failure? failure,
    bool clearFailure = false,
    LoadStatus? paymentsStatus,
    List<TuitionPayment>? payments,
    Failure? paymentsFailure,
    bool clearPaymentsFailure = false,
    LoadStatus? adjustmentsStatus,
    List<TuitionAdjustment>? adjustments,
    Failure? adjustmentsFailure,
    bool clearAdjustmentsFailure = false,
    DateTime? lastUpdated,
  }) {
    return TuitionDetailState(
      status: status ?? this.status,
      invoiceId: invoiceId,
      studentId: studentId,
      invoice: invoice ?? this.invoice,
      failure: clearFailure ? null : (failure ?? this.failure),
      paymentsStatus: paymentsStatus ?? this.paymentsStatus,
      payments: payments ?? this.payments,
      paymentsFailure: clearPaymentsFailure ? null : (paymentsFailure ?? this.paymentsFailure),
      adjustmentsStatus: adjustmentsStatus ?? this.adjustmentsStatus,
      adjustments: adjustments ?? this.adjustments,
      adjustmentsFailure: clearAdjustmentsFailure ? null : (adjustmentsFailure ?? this.adjustmentsFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    status,
    invoiceId,
    studentId,
    invoice,
    failure,
    paymentsStatus,
    payments,
    paymentsFailure,
    adjustmentsStatus,
    adjustments,
    adjustmentsFailure,
    lastUpdated,
  ];
}
