part of 'teacher_student_form_bloc.dart';

enum TeacherStudentFormMode { create, edit }

enum TeacherStudentFormStep { editing, preview }

enum TeacherStudentValidationError {
  missingRequired,
  invalidBirthDate,
  invalidParentContact,
  invalidBloodType,
  fieldTooLong,
}

sealed class TeacherStudentFormEvent extends Equatable {
  const TeacherStudentFormEvent();

  @override
  List<Object?> get props => [];
}

final class TeacherStudentFormCreateStarted extends TeacherStudentFormEvent {
  const TeacherStudentFormCreateStarted({required this.classroomId, this.classroomName = ''});

  final String classroomId;
  final String classroomName;

  @override
  List<Object?> get props => [classroomId, classroomName];
}

final class TeacherStudentFormEditStarted extends TeacherStudentFormEvent {
  const TeacherStudentFormEditStarted(this.detail);

  final StudentDetail detail;

  @override
  List<Object?> get props => [detail];
}

final class TeacherStudentFormCreatePreviewRequested extends TeacherStudentFormEvent {
  const TeacherStudentFormCreatePreviewRequested({required this.input, this.hasParentPhoneWithoutName = false});

  final CreateStudentInput input;
  final bool hasParentPhoneWithoutName;

  @override
  List<Object?> get props => [input, hasParentPhoneWithoutName];
}

final class TeacherStudentFormEditPreviewRequested extends TeacherStudentFormEvent {
  const TeacherStudentFormEditPreviewRequested(this.input);

  final UpdateStudentTeacherInput input;

  @override
  List<Object?> get props => [input];
}

final class TeacherStudentFormBackToEditRequested extends TeacherStudentFormEvent {
  const TeacherStudentFormBackToEditRequested();
}

final class TeacherStudentFormSubmitted extends TeacherStudentFormEvent {
  const TeacherStudentFormSubmitted();
}

final class TeacherStudentFormUnknownWriteCleared extends TeacherStudentFormEvent {
  const TeacherStudentFormUnknownWriteCleared();
}

/// Truy vấn đối soát dữ liệu thực từ máy chủ sau lỗi mạng/timeout trên biểu mẫu học sinh (`HN9-003`).
final class TeacherStudentFormReconcileRequested extends TeacherStudentFormEvent {
  const TeacherStudentFormReconcileRequested();
}

/// Giáo viên xác nhận một hồ sơ trùng họ tên/ngày sinh trên lớp chính là học sinh vừa tạo (`HN9-003`).
final class TeacherStudentFormReconcileCandidateConfirmed extends TeacherStudentFormEvent {
  const TeacherStudentFormReconcileCandidateConfirmed([this.candidate]);

  final StudentSummary? candidate;

  @override
  List<Object?> get props => [candidate];
}

/// Giáo viên xác nhận hồ sơ trùng tên/ngày sinh trên lớp là trẻ khác (sinh đôi/trùng tên) để mở khóa gửi lại (`HN9-003`).
final class TeacherStudentFormReconcileDistinctConfirmed extends TeacherStudentFormEvent {
  const TeacherStudentFormReconcileDistinctConfirmed();
}
