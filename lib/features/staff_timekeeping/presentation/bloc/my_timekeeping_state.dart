part of 'my_timekeeping_bloc.dart';

/// Trạng thái lịch sử chấm công và gửi phiếu điều chỉnh của giáo viên.
final class MyTimekeepingState extends Equatable {
  const MyTimekeepingState({
    this.status = LoadStatus.initial,
    this.data = const MyTimekeepingData(),
    this.failure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
  });

  final LoadStatus status;
  final MyTimekeepingData data;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  MyTimekeepingState copyWith({
    LoadStatus? status,
    MyTimekeepingData? data,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) {
    return MyTimekeepingState(
      status: status ?? this.status,
      data: data ?? this.data,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    );
  }

  @override
  List<Object?> get props => [status, data, failure, lastUpdated, submitStatus, submitFailure];
}
