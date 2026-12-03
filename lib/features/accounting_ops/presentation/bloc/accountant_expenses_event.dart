part of 'accountant_expenses_bloc.dart';

/// 3 phân mục chính trong Tab Chi phí & Bảng lương.
enum ExpensesSegment { payroll, purchase, operating }

/// Sự kiện cho BLoC Bảng lương, Chi mua sắm và Chi vận hành.
sealed class AccountantExpensesEvent extends Equatable {
  const AccountantExpensesEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantExpensesStarted extends AccountantExpensesEvent {
  const AccountantExpensesStarted({this.month});

  final AccountingMonth? month;

  @override
  List<Object?> get props => [month];
}

final class AccountantExpensesMonthChanged extends AccountantExpensesEvent {
  const AccountantExpensesMonthChanged(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

final class AccountantExpensesSegmentChanged extends AccountantExpensesEvent {
  const AccountantExpensesSegmentChanged(this.segment);

  final ExpensesSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class AccountantExpensesRefreshed extends AccountantExpensesEvent {
  const AccountantExpensesRefreshed();
}

final class AccountantSalaryRevealToggled extends AccountantExpensesEvent {
  const AccountantSalaryRevealToggled();
}

final class AccountantSalaryHidden extends AccountantExpensesEvent {
  const AccountantSalaryHidden();
}

final class AccountantPayrollAdjusted extends AccountantExpensesEvent {
  const AccountantPayrollAdjusted(this.input);

  final PayrollAdjustmentInput input;

  @override
  List<Object?> get props => [input];
}

/// Chuyển phiếu lương `draft → reviewed` (chờ Hiệu trưởng xác nhận).
final class AccountantPayrollMarkedReviewed extends AccountantExpensesEvent {
  const AccountantPayrollMarkedReviewed(this.payrollId);

  final String payrollId;

  @override
  List<Object?> get props => [payrollId];
}

/// Ghi nhận chi lương `confirmed → paid` sau khi Hiệu trưởng đã xác nhận.
final class AccountantPayrollMarkedPaid extends AccountantExpensesEvent {
  const AccountantPayrollMarkedPaid(this.input);

  final PayrollPayInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantPurchaseExpenseRecorded extends AccountantExpensesEvent {
  const AccountantPurchaseExpenseRecorded(this.input);

  final RecordPurchaseExpenseInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantOperatingRequestCreated extends AccountantExpensesEvent {
  const AccountantOperatingRequestCreated(this.input);

  final CreateOperatingRequestInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantOperatingExpenseRecorded extends AccountantExpensesEvent {
  const AccountantOperatingExpenseRecorded(this.input);

  final RecordOperatingExpenseInput input;

  @override
  List<Object?> get props => [input];
}
