part of 'student_monthly_attendance_bloc.dart';

final class StudentMonthlyAttendanceState extends Equatable {
  const StudentMonthlyAttendanceState({
    this.studentId = '',
    required this.month,
    this.status = LoadStatus.initial,
    this.records = const [],
    this.failure,
  });

  final String studentId;
  final DateTime month;
  final LoadStatus status;
  final List<AttendanceRecord> records;
  final Failure? failure;

  Map<String, AttendanceRecord> get byDateKey => {for (final r in records) r.dateKey: r};

  AttendanceTally get tally => AttendanceTally.from(records);

  StudentMonthlyAttendanceState copyWith({
    String? studentId,
    DateTime? month,
    LoadStatus? status,
    List<AttendanceRecord>? records,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return StudentMonthlyAttendanceState(
      studentId: studentId ?? this.studentId,
      month: month ?? this.month,
      status: status ?? this.status,
      records: records ?? this.records,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [studentId, month, status, records, failure];
}
