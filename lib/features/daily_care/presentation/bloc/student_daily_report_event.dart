part of 'student_daily_report_bloc.dart';

sealed class StudentDailyReportEvent extends Equatable {
  const StudentDailyReportEvent();

  @override
  List<Object?> get props => [];
}

/// Mở sheet: tải nhật ký đã có của trẻ để điền sẵn.
final class StudentDailyReportStarted extends StudentDailyReportEvent {
  const StudentDailyReportStarted({required this.studentId, required this.dateKey});

  final String studentId;
  final String dateKey;

  @override
  List<Object?> get props => [studentId, dateKey];
}

final class StudentDailyReportSubmitted extends StudentDailyReportEvent {
  const StudentDailyReportSubmitted(this.content);

  final CareContent content;

  @override
  List<Object?> get props => [content];
}
