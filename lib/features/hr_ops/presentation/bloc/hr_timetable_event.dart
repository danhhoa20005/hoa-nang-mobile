import 'package:equatable/equatable.dart';

sealed class HrTimetableEvent extends Equatable {
  const HrTimetableEvent();

  @override
  List<Object?> get props => const [];
}

final class HrTimetableStarted extends HrTimetableEvent {
  const HrTimetableStarted({this.startDate, this.days = 7});

  final DateTime? startDate;
  final int days;

  @override
  List<Object?> get props => [startDate, days];
}

final class HrTimetableRangeShifted extends HrTimetableEvent {
  const HrTimetableRangeShifted(this.deltaDays);

  final int deltaDays;

  @override
  List<Object?> get props => [deltaDays];
}

final class HrTimetableDaySelected extends HrTimetableEvent {
  const HrTimetableDaySelected(this.dateKey);

  final String dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class HrTimetableRefreshed extends HrTimetableEvent {
  const HrTimetableRefreshed();
}
