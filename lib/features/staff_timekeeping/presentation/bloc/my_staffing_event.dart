part of 'my_staffing_bloc.dart';

/// Sự kiện tải lịch phân công theo ngày (`/hr/my-staffing`).
sealed class MyStaffingEvent extends Equatable {
  const MyStaffingEvent();

  @override
  List<Object?> get props => [];
}

final class MyStaffingLoaded extends MyStaffingEvent {
  const MyStaffingLoaded(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class MyStaffingRefreshed extends MyStaffingEvent {
  const MyStaffingRefreshed();
}
