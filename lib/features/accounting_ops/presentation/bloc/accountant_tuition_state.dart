part of 'accountant_tuition_bloc.dart';

/// Trạng thái màn hình Quản lý Học phí & Thu tiền của Kế toán.
class AccountantTuitionState extends Equatable {
  AccountantTuitionState({
    AccountingMonth? month,
    this.segment = TuitionSegment.invoices,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.classrooms = const [],
    this.classroomFilter,
    this.statusFilter,
    this.searchQuery = '',
    this.invoices = const [],
    this.debtReport,
    this.feeSchedules = const [],
    this.refundRequests = const [],
    this.bulkPreview,
    this.bulkPreviewLoading = false,
    this.paymentsStatus = LoadStatus.initial,
    this.invoicePayments = const [],
    this.receiptStatus = LoadStatus.initial,
    this.selectedReceipt,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.feedbackMessage,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final TuitionSegment segment;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final List<FinanceClassroom> classrooms;
  final String? classroomFilter;
  final String? statusFilter;
  final String searchQuery;
  final List<AccountantInvoice> invoices;
  final DebtReportData? debtReport;
  final List<FeeScheduleEntry> feeSchedules;
  final List<TuitionRefundEntry> refundRequests;
  final BulkTuitionPreview? bulkPreview;
  final bool bulkPreviewLoading;
  final LoadStatus paymentsStatus;
  final List<InvoicePaymentRecord> invoicePayments;
  final LoadStatus receiptStatus;
  final InvoiceReceiptDetail? selectedReceipt;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isPeriodClosed => periodInfo?.isClosed ?? false;
  bool get hasActiveFilters => classroomFilter != null || statusFilter != null || searchQuery.trim().isNotEmpty;

  /// Danh sách hóa đơn đã thu ít nhất 1 phần để lập đề nghị hoàn phí.
  List<AccountantInvoice> get refundableInvoices =>
      invoices.where((inv) => !inv.isCancelled && inv.paidAmount > 0).toList(growable: false);

  AccountantTuitionState copyWith({
    AccountingMonth? month,
    TuitionSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    List<FinanceClassroom>? classrooms,
    String? classroomFilter,
    bool clearClassroomFilter = false,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? searchQuery,
    List<AccountantInvoice>? invoices,
    DebtReportData? debtReport,
    List<FeeScheduleEntry>? feeSchedules,
    List<TuitionRefundEntry>? refundRequests,
    BulkTuitionPreview? bulkPreview,
    bool clearBulkPreview = false,
    bool? bulkPreviewLoading,
    LoadStatus? paymentsStatus,
    List<InvoicePaymentRecord>? invoicePayments,
    LoadStatus? receiptStatus,
    InvoiceReceiptDetail? selectedReceipt,
    bool clearReceipt = false,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    bool clearWriteRecoveryFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) {
    return AccountantTuitionState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: periodInfo ?? this.periodInfo,
      classrooms: classrooms ?? this.classrooms,
      classroomFilter: clearClassroomFilter ? null : (classroomFilter ?? this.classroomFilter),
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      invoices: invoices ?? this.invoices,
      debtReport: debtReport ?? this.debtReport,
      feeSchedules: feeSchedules ?? this.feeSchedules,
      refundRequests: refundRequests ?? this.refundRequests,
      bulkPreview: clearBulkPreview ? null : (bulkPreview ?? this.bulkPreview),
      bulkPreviewLoading: bulkPreviewLoading ?? this.bulkPreviewLoading,
      paymentsStatus: paymentsStatus ?? this.paymentsStatus,
      invoicePayments: invoicePayments ?? this.invoicePayments,
      receiptStatus: receiptStatus ?? this.receiptStatus,
      selectedReceipt: clearReceipt ? null : (selectedReceipt ?? this.selectedReceipt),
      failure: clearFailure ? null : (failure ?? this.failure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      writeRecoveryFailure: clearWriteRecoveryFailure ? null : (writeRecoveryFailure ?? this.writeRecoveryFailure),
      feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    month,
    segment,
    status,
    periodInfo,
    classrooms,
    classroomFilter,
    statusFilter,
    searchQuery,
    invoices,
    debtReport,
    feeSchedules,
    refundRequests,
    bulkPreview,
    bulkPreviewLoading,
    paymentsStatus,
    invoicePayments,
    receiptStatus,
    selectedReceipt,
    failure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
