import 'package:equatable/equatable.dart';

/// Phân đoạn trong Tab 3 (Chấm công toàn trường / Nghỉ phép & Thiếu hụt / Thiết bị & Sinh trắc học).
enum HrAttendanceSegment { daily, leave, biometrics }

sealed class HrAttendanceEvent extends Equatable {
  const HrAttendanceEvent();

  @override
  List<Object?> get props => const [];
}

final class HrAttendanceStarted extends HrAttendanceEvent {
  const HrAttendanceStarted({this.date});

  final DateTime? date;

  @override
  List<Object?> get props => [date];
}

final class HrAttendanceRefreshed extends HrAttendanceEvent {
  const HrAttendanceRefreshed();
}

final class HrAttendanceDateChanged extends HrAttendanceEvent {
  const HrAttendanceDateChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class HrAttendanceSegmentChanged extends HrAttendanceEvent {
  const HrAttendanceSegmentChanged(this.segment);

  final HrAttendanceSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class HrDeviceMappingsRequested extends HrAttendanceEvent {
  const HrDeviceMappingsRequested(this.deviceId);

  final String deviceId;

  @override
  List<Object?> get props => [deviceId];
}

final class HrDeviceMappingSaved extends HrAttendanceEvent {
  const HrDeviceMappingSaved({
    required this.deviceId,
    required this.externalPersonId,
    required this.subjectType,
    required this.subjectId,
    this.displayName = '',
    this.note = '',
  });

  final String deviceId;
  final String externalPersonId;
  final String subjectType;
  final String subjectId;
  final String displayName;
  final String note;

  @override
  List<Object?> get props => [deviceId, externalPersonId, subjectType, subjectId, displayName, note];
}

final class HrDeviceMappingDeleted extends HrAttendanceEvent {
  const HrDeviceMappingDeleted({required this.deviceId, required this.mappingId});

  final String deviceId;
  final String mappingId;

  @override
  List<Object?> get props => [deviceId, mappingId];
}

final class HrAttendanceFeedbackCleared extends HrAttendanceEvent {
  const HrAttendanceFeedbackCleared();
}
