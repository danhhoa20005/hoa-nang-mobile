part of 'tuition_list_bloc.dart';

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
