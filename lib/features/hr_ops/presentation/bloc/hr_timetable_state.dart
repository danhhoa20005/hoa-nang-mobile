import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_drilldown_entities.dart';

/// Trạng thái lịch làm việc nhiều ngày (`HR10`).
class HrTimetableState extends Equatable {
  const HrTimetableState({
    required this.startDate,
    this.days = 7,
    this.status = LoadStatus.initial,
    this.report,
    this.selectedDateKey,
    this.failure,
  });

  final DateTime startDate;
  final int days;
  final LoadStatus status;
  final HrTimetableReport? report;
  final String? selectedDateKey;
  final Failure? failure;

  HrTimetableDay? get selectedDay {
    final list = report?.days ?? const <HrTimetableDay>[];
    if (list.isEmpty) return null;
    if (selectedDateKey == null) return list.first;
    for (final day in list) {
      if (day.date == selectedDateKey) return day;
    }
    return list.first;
  }

  HrTimetableState copyWith({
    DateTime? startDate,
    int? days,
    LoadStatus? status,
    HrTimetableReport? report,
    String? selectedDateKey,
    Failure? failure,
    bool clearFailure = false,
  }) => HrTimetableState(
    startDate: startDate ?? this.startDate,
    days: days ?? this.days,
    status: status ?? this.status,
    report: report ?? this.report,
    selectedDateKey: selectedDateKey ?? this.selectedDateKey,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [startDate, days, status, report, selectedDateKey, failure];
}
