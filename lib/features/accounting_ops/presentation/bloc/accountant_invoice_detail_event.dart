part of 'accountant_invoice_detail_bloc.dart';

/// Sự kiện tải chi tiết hóa đơn (`AC04`) và hồ sơ học phí nhiều kỳ của học sinh (`AC03`).
sealed class AccountantInvoiceDetailEvent extends Equatable {
  const AccountantInvoiceDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantInvoiceDetailLoaded extends AccountantInvoiceDetailEvent {
  const AccountantInvoiceDetailLoaded(this.invoiceId);

  final String invoiceId;

  @override
  List<Object?> get props => [invoiceId];
}

final class AccountantStudentTuitionLoaded extends AccountantInvoiceDetailEvent {
  const AccountantStudentTuitionLoaded(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}
