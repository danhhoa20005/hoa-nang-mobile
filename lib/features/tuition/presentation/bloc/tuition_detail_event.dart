part of 'tuition_detail_bloc.dart';

sealed class TuitionDetailEvent extends Equatable {
  const TuitionDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Tải chi tiết hóa đơn: xác minh phạm vi của [initialInvoice] (từ `state.extra`) nếu hợp lệ,
/// hoặc tải từ `GET /finance/tuition/student/:studentId` (hỗ trợ [candidateStudentIds] khi deep-link nhiều bé).
final class TuitionDetailStarted extends TuitionDetailEvent {
  const TuitionDetailStarted({
    required this.invoiceId,
    this.initialInvoice,
    this.studentId,
    this.candidateStudentIds = const <String>[],
    this.revalidateInitial = false,
  });

  final String invoiceId;
  final TuitionInvoice? initialInvoice;
  final String? studentId;
  final List<String> candidateStudentIds;
  final bool revalidateInitial;

  @override
  List<Object?> get props => [invoiceId, initialInvoice, studentId, candidateStudentIds, revalidateInitial];
}

final class TuitionDetailRefreshed extends TuitionDetailEvent {
  const TuitionDetailRefreshed();
}
