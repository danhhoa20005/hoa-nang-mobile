part of 'my_staffing_bloc.dart';

/// Trạng thái lịch phân công theo ngày của giáo viên.
final class MyStaffingState extends Equatable {
  const MyStaffingState({
    this.status = LoadStatus.initial,
    required this.selectedDate,
    this.data,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final DateTime selectedDate;
  final MyStaffingData? data;
  final Failure? failure;
  final DateTime? lastUpdated;

  MyStaffingState copyWith({
    LoadStatus? status,
    DateTime? selectedDate,
    MyStaffingData? data,
    bool clearData = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return MyStaffingState(
      status: status ?? this.status,
      selectedDate: selectedDate ?? this.selectedDate,
      data: clearData ? null : (data ?? this.data),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, selectedDate, data, failure, lastUpdated];
}
