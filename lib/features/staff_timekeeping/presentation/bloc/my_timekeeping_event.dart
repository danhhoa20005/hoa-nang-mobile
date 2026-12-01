part of 'my_timekeeping_bloc.dart';

/// Sự kiện màn hình chấm công cá nhân và gửi phiếu điều chỉnh công.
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
