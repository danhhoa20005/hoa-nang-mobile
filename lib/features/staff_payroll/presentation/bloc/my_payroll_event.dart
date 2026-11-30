part of 'my_payroll_bloc.dart';

/// Sự kiện chọn kỳ tháng/năm và tải phiếu lương cá nhân.
sealed class MyPayrollEvent extends Equatable {
  const MyPayrollEvent();

  @override
  List<Object?> get props => [];
}

final class MyPayrollRequested extends MyPayrollEvent {
  const MyPayrollRequested({required this.month, required this.year});

  final int month;
  final int year;

  @override
  List<Object?> get props => [month, year];
}

final class MyPayrollRefreshed extends MyPayrollEvent {
  const MyPayrollRefreshed();
}
