part of 'accountant_invoice_detail_bloc.dart';

/// Trạng thái tải chi tiết điều chỉnh/thanh toán hóa đơn (`AC04`) và hồ sơ học phí trẻ (`AC03`).
final class AccountantInvoiceDetailState extends Equatable {
  const AccountantInvoiceDetailState({
    this.detailStatus = LoadStatus.initial,
    this.adjustments = const [],
    this.payments = const [],
    this.adjustmentsFailure,
    this.paymentsFailure,
    this.studentStatus = LoadStatus.initial,
    this.studentInvoices = const [],
    this.studentFailure,
  });

  final LoadStatus detailStatus;
  final List<InvoiceAdjustmentRecord> adjustments;
  final List<InvoicePaymentRecord> payments;
  final Failure? adjustmentsFailure;
  final Failure? paymentsFailure;

  final LoadStatus studentStatus;
  final List<AccountantInvoice> studentInvoices;
  final Failure? studentFailure;

  /// Tổng phải thu qua các kỳ (loại hóa đơn đã hủy).
  int get studentTotalBilled =>
      studentInvoices.where((e) => !e.isCancelled).fold(0, (sum, inv) => sum + inv.totalAmount);

  /// Tổng đã thu qua các kỳ (loại hóa đơn đã hủy).
  int get studentTotalPaid => studentInvoices.where((e) => !e.isCancelled).fold(0, (sum, inv) => sum + inv.paidAmount);

  /// Tổng công nợ còn lại qua các kỳ.
  int get studentTotalRemaining =>
      studentInvoices.where((e) => !e.isCancelled).fold(0, (sum, inv) => sum + inv.remainingAmount);

  /// Số hóa đơn đã quá hạn.
  int get studentOverdueCount => studentInvoices.where((e) => e.isOverdue()).length;

  AccountantInvoiceDetailState copyWith({
    LoadStatus? detailStatus,
    List<InvoiceAdjustmentRecord>? adjustments,
    List<InvoicePaymentRecord>? payments,
    Failure? adjustmentsFailure,
    bool clearAdjustmentsFailure = false,
    Failure? paymentsFailure,
    bool clearPaymentsFailure = false,
    LoadStatus? studentStatus,
    List<AccountantInvoice>? studentInvoices,
    Failure? studentFailure,
    bool clearStudentFailure = false,
  }) {
    return AccountantInvoiceDetailState(
      detailStatus: detailStatus ?? this.detailStatus,
      adjustments: adjustments ?? this.adjustments,
      payments: payments ?? this.payments,
      adjustmentsFailure: clearAdjustmentsFailure ? null : (adjustmentsFailure ?? this.adjustmentsFailure),
      paymentsFailure: clearPaymentsFailure ? null : (paymentsFailure ?? this.paymentsFailure),
      studentStatus: studentStatus ?? this.studentStatus,
      studentInvoices: studentInvoices ?? this.studentInvoices,
      studentFailure: clearStudentFailure ? null : (studentFailure ?? this.studentFailure),
    );
  }

  @override
  List<Object?> get props => [
    detailStatus,
    adjustments,
    payments,
    adjustmentsFailure,
    paymentsFailure,
    studentStatus,
    studentInvoices,
    studentFailure,
  ];
}
