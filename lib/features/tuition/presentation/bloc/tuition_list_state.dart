part of 'tuition_list_bloc.dart';

final class TuitionListState extends Equatable {
  const TuitionListState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.invoices = const [],
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final List<TuitionInvoice> invoices;
  final Failure? failure;
  final DateTime? lastUpdated;

  int get totalRemaining => invoices.fold(0, (sum, inv) => sum + inv.remainingAmount);

  int get unpaidCount => invoices.where((inv) => inv.isOutstanding).length;

  TuitionListState copyWith({LoadStatus? status, Failure? failure, bool clearFailure = false}) {
    return TuitionListState(
      status: status ?? this.status,
      studentId: studentId,
      invoices: invoices,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, invoices, failure, lastUpdated];
}
