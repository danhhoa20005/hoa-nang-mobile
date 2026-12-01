part of 'parent_attendance_bloc.dart';

final class ParentAttendanceState extends Equatable {
  const ParentAttendanceState({
    this.studentId,
    this.month,
    this.status = LoadStatus.initial,
    this.records = const [],
    this.failure,
    this.lastUpdated,
  });

  final String? studentId;

  /// Ngày 1 của tháng đang xem.
  final DateTime? month;
  final LoadStatus status;

  /// Mới nhất trước.
  final List<AttendanceRecord> records;
  final Failure? failure;
  final DateTime? lastUpdated;

  AttendanceTally get tally => AttendanceTally.from(records);

  /// Tra bản ghi theo dateKey cho ô lịch.
  Map<String, AttendanceRecord> get byDateKey => {for (final r in records) r.dateKey: r};

  ParentAttendanceState copyWith({
    LoadStatus? status,
    List<AttendanceRecord>? records,
    Failure? failure,
    DateTime? lastUpdated,
  }) {
    return ParentAttendanceState(
      studentId: studentId,
      month: month,
      status: status ?? this.status,
      records: records ?? this.records,
      failure: failure,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [studentId, month, status, records, failure, lastUpdated];
}
