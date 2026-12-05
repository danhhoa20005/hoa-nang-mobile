part of 'teacher_student_form_bloc.dart';

final class TeacherStudentFormState extends Equatable {
  const TeacherStudentFormState({
    this.mode = TeacherStudentFormMode.create,
    this.step = TeacherStudentFormStep.editing,
    this.classroomId = '',
    this.classroomName = '',
    this.studentId = '',
    this.initialDetail,
    this.createDraft,
    this.editDraft,
    this.validationError,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.savedDetail,
    this.forbidden = false,
  });

  final TeacherStudentFormMode mode;
  final TeacherStudentFormStep step;
  final String classroomId;
  final String classroomName;
  final String studentId;
  final StudentDetail? initialDetail;
  final CreateStudentInput? createDraft;
  final UpdateStudentTeacherInput? editDraft;
  final TeacherStudentValidationError? validationError;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final StudentDetail? savedDetail;
  final bool forbidden;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;

  TeacherStudentFormState copyWith({
    TeacherStudentFormStep? step,
    CreateStudentInput? createDraft,
    UpdateStudentTeacherInput? editDraft,
    TeacherStudentValidationError? validationError,
    bool clearValidation = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    StudentDetail? savedDetail,
    bool? forbidden,
  }) {
    return TeacherStudentFormState(
      mode: mode,
      step: step ?? this.step,
      classroomId: classroomId,
      classroomName: classroomName,
      studentId: studentId,
      initialDetail: initialDetail,
      createDraft: createDraft ?? this.createDraft,
      editDraft: editDraft ?? this.editDraft,
      validationError: clearValidation ? null : (validationError ?? this.validationError),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      savedDetail: savedDetail ?? this.savedDetail,
      forbidden: forbidden ?? this.forbidden,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    step,
    classroomId,
    classroomName,
    studentId,
    initialDetail,
    createDraft,
    editDraft,
    validationError,
    submitStatus,
    submitFailure,
    savedDetail,
    forbidden,
  ];
}
