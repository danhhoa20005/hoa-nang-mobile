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
    this.isReconciling = false,
    this.reconcileCandidates = const [],
    this.draftIdempotencyKey = '',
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
  final bool isReconciling;
  final List<StudentSummary> reconcileCandidates;
  final String draftIdempotencyKey;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;

  /// `true` khi thao tác tạo/cập nhật học sinh gặp lỗi chưa xác minh kết quả máy chủ hoặc còn hồ sơ nghi vấn (`HN9-003`).
  bool get hasUnknownWrite =>
      (submitStatus == SubmitStatus.failure &&
          (submitFailure is TimeoutFailure ||
              submitFailure is NetworkFailure ||
              submitFailure is MalformedResponseFailure)) ||
      reconcileCandidates.isNotEmpty;

  /// Khóa toàn bộ thao tác gửi lại, quay lại sửa và chuyển xem trước khi đang gửi hoặc chưa đối soát xong.
  bool get isWriteLocked => isSubmitting || isReconciling || hasUnknownWrite;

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
    bool? isReconciling,
    List<StudentSummary>? reconcileCandidates,
    String? draftIdempotencyKey,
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
      isReconciling: isReconciling ?? this.isReconciling,
      reconcileCandidates: reconcileCandidates == null
          ? this.reconcileCandidates
          : List<StudentSummary>.unmodifiable(reconcileCandidates),
      draftIdempotencyKey: draftIdempotencyKey ?? this.draftIdempotencyKey,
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
    isReconciling,
    reconcileCandidates,
    draftIdempotencyKey,
  ];
}
