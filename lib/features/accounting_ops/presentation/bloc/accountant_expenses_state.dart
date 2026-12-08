part of 'accountant_expenses_bloc.dart';

/// Trạng thái màn hình Chi phí & Bảng lương của Kế toán.
class AccountantExpensesState extends Equatable {
  AccountantExpensesState({
    AccountingMonth? month,
    this.segment = ExpensesSegment.payroll,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.salaryRevealed = false,
    this.payrollSummary,
    this.expenseOrders = const [],
    this.purchaseExpenses,
    this.operatingRequests = const [],
    this.operatingExpenses,
    this.failure,
    this.partialFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.feedbackMessage,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final ExpensesSegment segment;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final bool salaryRevealed;
  final PayrollMonthSummary? payrollSummary;
  final List<ExpenseOrderItem> expenseOrders;
  final PurchaseExpensePageData? purchaseExpenses;
  final List<OperatingExpenseRequestItem> operatingRequests;
  final OperatingExpensePageData? operatingExpenses;
  final Failure? failure;
  final Failure? partialFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  /// SECURITY (`NEW-R22-02`): Fail-closed — chỉ mở thao tác ghi sổ khi kỳ kế toán xác nhận rõ `open`.
  bool get isPeriodClosed => !(periodInfo?.isOpen ?? false);

  AccountantExpensesState copyWith({
    AccountingMonth? month,
    ExpensesSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    bool clearPeriodInfo = false,
    bool? salaryRevealed,
    PayrollMonthSummary? payrollSummary,
    bool clearPayrollSummary = false,
    List<ExpenseOrderItem>? expenseOrders,
    PurchaseExpensePageData? purchaseExpenses,
    bool clearPurchaseExpenses = false,
    List<OperatingExpenseRequestItem>? operatingRequests,
    OperatingExpensePageData? operatingExpenses,
    bool clearOperatingExpenses = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    bool clearWriteRecoveryFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) {
    return AccountantExpensesState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: clearPeriodInfo ? null : (periodInfo ?? this.periodInfo),
      salaryRevealed: salaryRevealed ?? this.salaryRevealed,
      payrollSummary: clearPayrollSummary ? null : (payrollSummary ?? this.payrollSummary),
      expenseOrders: expenseOrders ?? this.expenseOrders,
      purchaseExpenses: clearPurchaseExpenses ? null : (purchaseExpenses ?? this.purchaseExpenses),
      operatingRequests: operatingRequests ?? this.operatingRequests,
      operatingExpenses: clearOperatingExpenses ? null : (operatingExpenses ?? this.operatingExpenses),
      failure: clearFailure ? null : (failure ?? this.failure),
      partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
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
    salaryRevealed,
    payrollSummary,
    expenseOrders,
    purchaseExpenses,
    operatingRequests,
    operatingExpenses,
    failure,
    partialFailure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
