part of 'accountant_overview_bloc.dart';

/// Sự kiện cho BLoC Tổng quan tài chính Kế toán.
sealed class AccountantOverviewEvent extends Equatable {
  const AccountantOverviewEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantOverviewStarted extends AccountantOverviewEvent {
  const AccountantOverviewStarted({this.month});

  final AccountingMonth? month;

  @override
  List<Object?> get props => [month];
}

final class AccountantOverviewMonthChanged extends AccountantOverviewEvent {
  const AccountantOverviewMonthChanged(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

final class AccountantOverviewRefreshed extends AccountantOverviewEvent {
  const AccountantOverviewRefreshed();
}
