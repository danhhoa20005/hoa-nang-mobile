part of 'my_timekeeping_bloc.dart';

/// Sự kiện màn hình chấm công cá nhân và quản lý đơn điều chỉnh / bù công.
sealed class MyTimekeepingEvent extends Equatable {
  const MyTimekeepingEvent();

  @override
  List<Object?> get props => [];
}

final class MyTimekeepingLoaded extends MyTimekeepingEvent {
  const MyTimekeepingLoaded();
}

final class MyTimekeepingRefreshed extends MyTimekeepingEvent {
  const MyTimekeepingRefreshed();
}

final class TimekeepingCorrectionSubmitted extends MyTimekeepingEvent {
  const TimekeepingCorrectionSubmitted(this.input);

  final CorrectionRequestInput input;

  @override
  List<Object?> get props => [input];
}

final class TimekeepingAdjustmentDraftSaved extends MyTimekeepingEvent {
  const TimekeepingAdjustmentDraftSaved({
    required this.workDate,
    required this.adjustmentType,
    required this.requestedTime,
    this.requestedDayOffset = 0,
    required this.reason,
  });

  final String workDate;
  final String adjustmentType;
  final String requestedTime;
  final int requestedDayOffset;
  final String reason;

  @override
  List<Object?> get props => [workDate, adjustmentType, requestedTime, requestedDayOffset, reason];
}

final class TimekeepingAdjustmentUpdated extends MyTimekeepingEvent {
  const TimekeepingAdjustmentUpdated({
    required this.id,
    required this.version,
    required this.workDate,
    required this.adjustmentType,
    required this.requestedTime,
    this.requestedDayOffset = 0,
    required this.reason,
  });

  final String id;
  final int version;
  final String workDate;
  final String adjustmentType;
  final String requestedTime;
  final int requestedDayOffset;
  final String reason;

  @override
  List<Object?> get props => [id, version, workDate, adjustmentType, requestedTime, requestedDayOffset, reason];
}

final class TimekeepingAdjustmentSubmitted extends MyTimekeepingEvent {
  const TimekeepingAdjustmentSubmitted({required this.id, required this.version});

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

final class TimekeepingAdjustmentCancelled extends MyTimekeepingEvent {
  const TimekeepingAdjustmentCancelled({required this.id, required this.version, this.cancelReason = ''});

  final String id;
  final int version;
  final String cancelReason;

  @override
  List<Object?> get props => [id, version, cancelReason];
}
