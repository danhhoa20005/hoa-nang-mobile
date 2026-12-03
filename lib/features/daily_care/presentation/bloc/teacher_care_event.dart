part of 'teacher_care_bloc.dart';

sealed class TeacherCareEvent extends Equatable {
  const TeacherCareEvent();

  @override
  List<Object?> get props => [];
}

/// Mở trang hoặc giáo viên đổi lớp (ClassSelectorBloc).
final class TeacherCareClassChanged extends TeacherCareEvent {
  const TeacherCareClassChanged(this.classroomId, {this.loadDietaryAlerts = true});

  final String classroomId;
  final bool loadDietaryAlerts;

  @override
  List<Object?> get props => [classroomId, loadDietaryAlerts];
}

final class TeacherCareRefreshed extends TeacherCareEvent {
  const TeacherCareRefreshed();
}

/// Chọn ngày ghi sổ (không cho ngày tương lai).
final class TeacherCareDateChanged extends TeacherCareEvent {
  const TeacherCareDateChanged(this.dateKey);

  final String dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class TeacherCareFieldChanged extends TeacherCareEvent {
  const TeacherCareFieldChanged(this.field, this.value);

  final CareField field;
  final String value;

  @override
  List<Object?> get props => [field, value];
}

/// Sửa lưu ý riêng của MỘT trẻ (gắn theo studentId).
final class TeacherCareNoteChanged extends TeacherCareEvent {
  const TeacherCareNoteChanged(this.studentId, this.note);

  final String studentId;
  final String note;

  @override
  List<Object?> get props => [studentId, note];
}

/// Bỏ thay đổi, quay về bản đã lưu trên server.
final class TeacherCareDraftDiscarded extends TeacherCareEvent {
  const TeacherCareDraftDiscarded();
}

/// Gửi sổ (sau khi giáo viên đã xem lại và xác nhận).
final class TeacherCareSubmitted extends TeacherCareEvent {
  const TeacherCareSubmitted();
}
