part of 'tuition_list_bloc.dart';

enum TuitionStatusFilter { all, unpaid, paid }

sealed class TuitionListEvent extends Equatable {
  const TuitionListEvent();

  @override
  List<Object?> get props => [];
}

final class TuitionListStarted extends TuitionListEvent {
  const TuitionListStarted(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class TuitionListRefreshed extends TuitionListEvent {
  const TuitionListRefreshed();
}

final class TuitionPeriodSelected extends TuitionListEvent {
  const TuitionPeriodSelected(this.period);

  final String? period;

  @override
  List<Object?> get props => [period];
}

final class TuitionStatusFilterChanged extends TuitionListEvent {
  const TuitionStatusFilterChanged(this.filter);

  final TuitionStatusFilter filter;

  @override
  List<Object?> get props => [filter];
}
