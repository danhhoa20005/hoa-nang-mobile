part of 'teacher_attendance_bloc.dart';

sealed class TeacherAttendanceEvent extends Equatable {
  const TeacherAttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm event tải dữ liệu, dùng chung transformer `restartable`.
sealed class TeacherAttendanceLoadEvent extends TeacherAttendanceEvent {
  const TeacherAttendanceLoadEvent();
}

/// Mở màn, đổi lớp hoặc đổi ngày (`YYYY-MM-DD`).
final class TeacherAttendanceScopeChanged extends TeacherAttendanceLoadEvent {
  const TeacherAttendanceScopeChanged({required this.classroomId, required this.dateKey});

  final String classroomId;
  final String dateKey;

  @override
  List<Object?> get props => [classroomId, dateKey];
}

final class TeacherAttendanceRefreshed extends TeacherAttendanceLoadEvent {
  const TeacherAttendanceRefreshed();
}

/// Xóa dữ liệu điểm danh khi giáo viên không còn lớp được phân công.
final class TeacherAttendanceScopeCleared extends TeacherAttendanceLoadEvent {
  const TeacherAttendanceScopeCleared();
}

final class TeacherAttendanceStatusChanged extends TeacherAttendanceEvent {
  const TeacherAttendanceStatusChanged(this.studentId, this.status);

  final String studentId;
  final AttendanceStatus status;

  @override
  List<Object?> get props => [studentId, status];
}

final class TeacherAttendanceNoteChanged extends TeacherAttendanceEvent {
  const TeacherAttendanceNoteChanged(this.studentId, this.note);

  final String studentId;
  final String note;

  @override
  List<Object?> get props => [studentId, note];
}

final class TeacherAttendanceSearchChanged extends TeacherAttendanceEvent {
  const TeacherAttendanceSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TeacherAttendanceFilterChanged extends TeacherAttendanceEvent {
  const TeacherAttendanceFilterChanged(this.filter);

  final TeacherAttendanceFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// "Có mặt tất cả" cho các bé chưa có trạng thái.
final class TeacherAttendanceAllPresentMarked extends TeacherAttendanceEvent {
  const TeacherAttendanceAllPresentMarked();
}

/// Hoàn tác thao tác "Có mặt tất cả" về trạng thái nháp trước đó của từng học sinh.
final class TeacherAttendanceBulkMarkUndone extends TeacherAttendanceEvent {
  const TeacherAttendanceBulkMarkUndone([this.previousStatuses = const {}]);

  final Map<String, AttendanceStatus?> previousStatuses;

  @override
  List<Object?> get props => [previousStatuses];
}

final class TeacherAttendanceSubmitted extends TeacherAttendanceEvent {
  const TeacherAttendanceSubmitted();
}
