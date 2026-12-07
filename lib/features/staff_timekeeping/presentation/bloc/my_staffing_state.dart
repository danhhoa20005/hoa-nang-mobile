part of 'my_staffing_bloc.dart';

/// Trạng thái lịch phân công theo ngày và thông báo nội bộ đã công bố của giáo viên.
final class MyStaffingState extends Equatable {
  const MyStaffingState({
    this.status = LoadStatus.initial,
    required this.selectedDate,
    this.data,
    this.notices = const [],
    this.noticesFailure,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final DateTime selectedDate;
  final MyStaffingData? data;
  final List<InternalNotice> notices;
  final Failure? noticesFailure;
  final Failure? failure;
  final DateTime? lastUpdated;

  MyStaffingState copyWith({
    LoadStatus? status,
    DateTime? selectedDate,
    MyStaffingData? data,
    bool clearData = false,
    List<InternalNotice>? notices,
    Failure? noticesFailure,
    bool clearNoticesFailure = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return MyStaffingState(
      status: status ?? this.status,
      selectedDate: selectedDate ?? this.selectedDate,
      data: clearData ? null : (data ?? this.data),
      notices: notices ?? this.notices,
      noticesFailure: clearNoticesFailure ? null : (noticesFailure ?? this.noticesFailure),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, selectedDate, data, notices, noticesFailure, failure, lastUpdated];
}
