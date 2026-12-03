part of 'accountant_cashbook_bloc.dart';

/// Trạng thái màn hình Sổ quỹ, Đối soát & Nhật ký kiểm toán lương.
class AccountantCashbookState extends Equatable {
  AccountantCashbookState({
    AccountingMonth? month,
    this.segment = CashbookSegment.ledger,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.cashbook,
    this.summary,
    this.auditLogs = const [],
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.feedbackMessage,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final CashbookSegment segment;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final CashbookSnapshot? cashbook;
  final AccountingSummaryReport? summary;
  final List<PayrollAuditLogEntry> auditLogs;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isPeriodClosed => periodInfo?.isClosed ?? false;

  AccountantCashbookState copyWith({
    AccountingMonth? month,
    CashbookSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    CashbookSnapshot? cashbook,
    AccountingSummaryReport? summary,
    List<PayrollAuditLogEntry>? auditLogs,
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
    return AccountantCashbookState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: periodInfo ?? this.periodInfo,
      cashbook: cashbook ?? this.cashbook,
      summary: summary ?? this.summary,
      auditLogs: auditLogs ?? this.auditLogs,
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
    cashbook,
    summary,
    auditLogs,
    failure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
