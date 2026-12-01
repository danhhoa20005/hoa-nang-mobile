part of 'tuition_detail_bloc.dart';

sealed class TuitionDetailEvent extends Equatable {
  const TuitionDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Tải chi tiết hóa đơn: dùng [initialInvoice] (từ `state.extra`) nếu có,
/// hoặc fallback tải `GET /finance/tuition/student/:studentId`.
final class TuitionDetailStarted extends TuitionDetailEvent {
  const TuitionDetailStarted({required this.invoiceId, this.initialInvoice, this.studentId});

  final String invoiceId;
  final TuitionInvoice? initialInvoice;
  final String? studentId;

  @override
  List<Object?> get props => [invoiceId, initialInvoice, studentId];
}

final class TuitionDetailRefreshed extends TuitionDetailEvent {
  const TuitionDetailRefreshed();
}
