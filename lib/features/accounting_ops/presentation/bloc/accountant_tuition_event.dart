part of 'accountant_tuition_bloc.dart';

/// 3 phân mục chính trong Tab Học phí & Thu tiền.
enum TuitionSegment { invoices, debtsSchedules, refunds }

/// Sự kiện cho BLoC quản lý Học phí, Công nợ, Biểu phí & Hoàn học phí.
sealed class AccountantTuitionEvent extends Equatable {
  const AccountantTuitionEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantTuitionStarted extends AccountantTuitionEvent {
  const AccountantTuitionStarted({this.month});

  final AccountingMonth? month;

  @override
  List<Object?> get props => [month];
}

final class AccountantTuitionMonthChanged extends AccountantTuitionEvent {
  const AccountantTuitionMonthChanged(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

final class AccountantTuitionSegmentChanged extends AccountantTuitionEvent {
  const AccountantTuitionSegmentChanged(this.segment);

  final TuitionSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class AccountantTuitionRefreshed extends AccountantTuitionEvent {
  const AccountantTuitionRefreshed({this.clearFilters = false, this.loadMoreInvoices = false});

  final bool clearFilters;
  final bool loadMoreInvoices;

  @override
  List<Object?> get props => [clearFilters, loadMoreInvoices];
}

final class AccountantTuitionClassroomChanged extends AccountantTuitionEvent {
  const AccountantTuitionClassroomChanged(this.classroomId);

  final String? classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class AccountantTuitionStatusFilterChanged extends AccountantTuitionEvent {
  const AccountantTuitionStatusFilterChanged(this.statusFilter);

  final String? statusFilter;

  @override
  List<Object?> get props => [statusFilter];
}

final class AccountantTuitionSearchChanged extends AccountantTuitionEvent {
  const AccountantTuitionSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class AccountantTuitionPaymentRecorded extends AccountantTuitionEvent {
  const AccountantTuitionPaymentRecorded(this.input);

  final RecordPaymentInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionAdjusted extends AccountantTuitionEvent {
  const AccountantTuitionAdjusted(this.input);

  final InvoiceAdjustmentInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionBulkPreviewed extends AccountantTuitionEvent {
  const AccountantTuitionBulkPreviewed(this.input);

  final BulkTuitionInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionBulkCreated extends AccountantTuitionEvent {
  const AccountantTuitionBulkCreated(this.input);

  final BulkTuitionInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionBulkPreviewCleared extends AccountantTuitionEvent {
  const AccountantTuitionBulkPreviewCleared();
}

final class AccountantTuitionDebtReminded extends AccountantTuitionEvent {
  const AccountantTuitionDebtReminded({this.overdueOnly = false});

  final bool overdueOnly;

  @override
  List<Object?> get props => [overdueOnly];
}

final class AccountantTuitionFeeScheduleSaved extends AccountantTuitionEvent {
  const AccountantTuitionFeeScheduleSaved(this.input);

  final FeeScheduleInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionFeeScheduleDeleted extends AccountantTuitionEvent {
  const AccountantTuitionFeeScheduleDeleted(this.scheduleId);

  final String scheduleId;

  @override
  List<Object?> get props => [scheduleId];
}

final class AccountantTuitionRefundCreated extends AccountantTuitionEvent {
  const AccountantTuitionRefundCreated(this.input);

  final CreateRefundInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionRefundPaid extends AccountantTuitionEvent {
  const AccountantTuitionRefundPaid(this.input);

  final PayRefundInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionPaymentsLoaded extends AccountantTuitionEvent {
  const AccountantTuitionPaymentsLoaded(this.invoiceId);

  final String invoiceId;

  @override
  List<Object?> get props => [invoiceId];
}

final class AccountantTuitionReceiptLoaded extends AccountantTuitionEvent {
  const AccountantTuitionReceiptLoaded(this.paymentId);

  final String paymentId;

  @override
  List<Object?> get props => [paymentId];
}
