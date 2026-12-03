import 'package:equatable/equatable.dart';

sealed class HrQuickActionEvent extends Equatable {
  const HrQuickActionEvent();

  @override
  List<Object?> get props => const [];
}

final class HrQuickEmployeeProfileRequested extends HrQuickActionEvent {
  const HrQuickEmployeeProfileRequested(this.employeeId);

  final String employeeId;

  @override
  List<Object?> get props => [employeeId];
}

final class HrQuickReplacementDataRequested extends HrQuickActionEvent {
  const HrQuickReplacementDataRequested(this.dateKey);

  final String dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class HrQuickReplacementSubmitted extends HrQuickActionEvent {
  const HrQuickReplacementSubmitted({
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

final class HrQuickActionFeedbackCleared extends HrQuickActionEvent {
  const HrQuickActionFeedbackCleared();
}
