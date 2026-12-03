import 'package:equatable/equatable.dart';

sealed class HrTodayOpsEvent extends Equatable {
  const HrTodayOpsEvent();

  @override
  List<Object?> get props => const [];
}

final class HrTodayOpsStarted extends HrTodayOpsEvent {
  const HrTodayOpsStarted();
}

final class HrTodayOpsRefreshed extends HrTodayOpsEvent {
  const HrTodayOpsRefreshed();
}

final class HrTodayOpsReplacementCreated extends HrTodayOpsEvent {
  const HrTodayOpsReplacementCreated({
    required this.date,
    required this.kind,
    required this.absentEmployeeId,
    required this.replacementEmployeeId,
    this.classroomId,
    this.shiftId,
    this.note = '',
  });

  final String date;
  final String kind;
  final String absentEmployeeId;
  final String replacementEmployeeId;
  final String? classroomId;
  final String? shiftId;
  final String note;

  @override
  List<Object?> get props => [date, kind, absentEmployeeId, replacementEmployeeId, classroomId, shiftId, note];
}

final class HrTodayOpsFeedbackCleared extends HrTodayOpsEvent {
  const HrTodayOpsFeedbackCleared();
}
