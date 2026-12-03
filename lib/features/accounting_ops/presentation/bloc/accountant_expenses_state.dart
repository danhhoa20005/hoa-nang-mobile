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
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isPeriodClosed => periodInfo?.isClosed ?? false;

  AccountantExpensesState copyWith({
    AccountingMonth? month,
    ExpensesSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    bool? salaryRevealed,
    PayrollMonthSummary? payrollSummary,
    List<ExpenseOrderItem>? expenseOrders,
    PurchaseExpensePageData? purchaseExpenses,
    List<OperatingExpenseRequestItem>? operatingRequests,
    OperatingExpensePageData? operatingExpenses,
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
    return AccountantExpensesState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: periodInfo ?? this.periodInfo,
      salaryRevealed: salaryRevealed ?? this.salaryRevealed,
      payrollSummary: payrollSummary ?? this.payrollSummary,
      expenseOrders: expenseOrders ?? this.expenseOrders,
      purchaseExpenses: purchaseExpenses ?? this.purchaseExpenses,
      operatingRequests: operatingRequests ?? this.operatingRequests,
      operatingExpenses: operatingExpenses ?? this.operatingExpenses,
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
    salaryRevealed,
    payrollSummary,
    expenseOrders,
    purchaseExpenses,
    operatingRequests,
    operatingExpenses,
    failure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
