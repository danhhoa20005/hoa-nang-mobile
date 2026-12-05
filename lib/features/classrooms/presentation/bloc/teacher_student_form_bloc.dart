import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';

part 'teacher_student_form_event.dart';
part 'teacher_student_form_state.dart';

/// BLoC biểu mẫu Thêm / Sửa hồ sơ học sinh dành cho Giáo viên (có bước Xem trước bắt buộc).
///
/// SECURITY:
/// - Thêm mới chỉ gửi đúng `TEACHER_CREATE_FIELDS` + `classroomId`.
/// - Sửa chỉ gửi đúng `TEACHER_MUTABLE` (`healthInsuranceCode`, `bloodType`, `notes`).
class TeacherStudentFormBloc extends Bloc<TeacherStudentFormEvent, TeacherStudentFormState> {
  TeacherStudentFormBloc({
    required CreateStudent createStudent,
    required UpdateStudentByTeacher updateStudent,
    DateTime Function()? clock,
  }) : _createStudent = createStudent,
       _updateStudent = updateStudent,
       _clock = clock ?? DateTime.now,
       super(const TeacherStudentFormState()) {
    on<TeacherStudentFormCreateStarted>(_onCreateStarted);
    on<TeacherStudentFormEditStarted>(_onEditStarted);
    on<TeacherStudentFormCreatePreviewRequested>(_onCreatePreview);
    on<TeacherStudentFormEditPreviewRequested>(_onEditPreview);
    on<TeacherStudentFormBackToEditRequested>(_onBackToEdit);
    on<TeacherStudentFormUnknownWriteCleared>(_onUnknownWriteCleared);
    on<TeacherStudentFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  static final RegExp _phoneRe = RegExp(r'^(0|\+84)\d{9,10}$');
  static final Set<String> _validBlood = {'', ...PreschoolEnums.bloodTypes};

  static bool isValidVietnamPhone(String phone) {
    final rawPhone = phone.replaceAll(RegExp(r'[.\s()-]'), '').trim();
    return _phoneRe.hasMatch(rawPhone);
  }

  final CreateStudent _createStudent;
  final UpdateStudentByTeacher _updateStudent;
  final DateTime Function() _clock;

  void _onCreateStarted(TeacherStudentFormCreateStarted event, Emitter<TeacherStudentFormState> emit) {
    emit(
      TeacherStudentFormState(
        mode: TeacherStudentFormMode.create,
        classroomId: event.classroomId.trim(),
        classroomName: event.classroomName.trim(),
      ),
    );
  }

  void _onEditStarted(TeacherStudentFormEditStarted event, Emitter<TeacherStudentFormState> emit) {
    emit(
      TeacherStudentFormState(
        mode: TeacherStudentFormMode.edit,
        studentId: event.detail.summary.id,
        classroomId: event.detail.summary.classroomId ?? '',
        classroomName: event.detail.summary.className,
        initialDetail: event.detail,
      ),
    );
  }

  void _onCreatePreview(TeacherStudentFormCreatePreviewRequested event, Emitter<TeacherStudentFormState> emit) {
    if (state.isSubmitting) return;
    final err = _validateCreate(event.input, event.hasParentPhoneWithoutName);
    if (err != null) {
      emit(state.copyWith(validationError: err, clearSubmitFailure: true));
      return;
    }
    emit(
      state.copyWith(
        createDraft: event.input,
        step: TeacherStudentFormStep.preview,
        clearValidation: true,
        clearSubmitFailure: true,
        submitStatus: SubmitStatus.idle,
      ),
    );
  }

  void _onEditPreview(TeacherStudentFormEditPreviewRequested event, Emitter<TeacherStudentFormState> emit) {
    if (state.isSubmitting) return;
    final err = _validateEdit(event.input);
    if (err != null) {
      emit(state.copyWith(validationError: err, clearSubmitFailure: true));
      return;
    }
    emit(
      state.copyWith(
        editDraft: event.input,
        step: TeacherStudentFormStep.preview,
        clearValidation: true,
        clearSubmitFailure: true,
        submitStatus: SubmitStatus.idle,
      ),
    );
  }

  void _onBackToEdit(TeacherStudentFormBackToEditRequested event, Emitter<TeacherStudentFormState> emit) {
    if (state.isSubmitting) return;
    emit(state.copyWith(step: TeacherStudentFormStep.editing, clearValidation: true, clearSubmitFailure: true));
  }

  void _onUnknownWriteCleared(TeacherStudentFormUnknownWriteCleared event, Emitter<TeacherStudentFormState> emit) {
    if (state.isSubmitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true));
  }

  Future<void> _onSubmitted(TeacherStudentFormSubmitted event, Emitter<TeacherStudentFormState> emit) async {
    if (state.isSubmitting || state.step != TeacherStudentFormStep.preview) return;
    if (state.mode == TeacherStudentFormMode.create && state.createDraft == null) return;
    if (state.mode == TeacherStudentFormMode.edit && (state.editDraft == null || state.studentId.isEmpty)) return;

    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final result = state.mode == TeacherStudentFormMode.create
        ? await _createStudent(state.createDraft!)
        : await _updateStudent(state.studentId, state.editDraft!);
    if (emit.isDone || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: failure,
          forbidden: failure is ForbiddenFailure ? true : state.forbidden,
        ),
      ),
      (detail) =>
          emit(state.copyWith(submitStatus: SubmitStatus.success, savedDetail: detail, clearSubmitFailure: true)),
    );
  }

  TeacherStudentValidationError? _validateCreate(CreateStudentInput input, bool hasOrphanPhone) {
    if (input.classroomId.trim().isEmpty ||
        input.fullName.trim().isEmpty ||
        input.birthDateIso.trim().isEmpty ||
        !const {'male', 'female'}.contains(input.gender.trim())) {
      return TeacherStudentValidationError.missingRequired;
    }
    if (!_isValidPreschoolBirthDate(input.birthDateIso.trim())) {
      return TeacherStudentValidationError.invalidBirthDate;
    }
    if (!_validBlood.contains(input.bloodType.trim().toUpperCase())) {
      return TeacherStudentValidationError.invalidBloodType;
    }
    if (_exceedsCreateLimits(input)) {
      return TeacherStudentValidationError.fieldTooLong;
    }
    if (hasOrphanPhone || !_areParentsValid(input.parents)) {
      return TeacherStudentValidationError.invalidParentContact;
    }
    return null;
  }

  TeacherStudentValidationError? _validateEdit(UpdateStudentTeacherInput input) {
    final blood = (input.bloodType ?? '').trim().toUpperCase();
    if (!_validBlood.contains(blood)) return TeacherStudentValidationError.invalidBloodType;
    if ((input.healthInsuranceCode ?? '').trim().length > 30 || (input.notes ?? '').trim().length > 2000) {
      return TeacherStudentValidationError.fieldTooLong;
    }
    return null;
  }

  bool _isValidPreschoolBirthDate(String iso) {
    final parsed = SchoolTime.parseDateKey(iso);
    if (parsed == null) return false;
    final now = SchoolTime.now(_clock());
    final today = DateTime(now.year, now.month, now.day);
    final bd = DateTime(parsed.year, parsed.month, parsed.day);
    if (bd.isAfter(today)) return false;
    final ageDays = today.difference(bd).inDays;
    return ageDays <= (12 * 366);
  }

  bool _exceedsCreateLimits(CreateStudentInput input) {
    return input.fullName.trim().length > 120 ||
        input.healthInsuranceCode.trim().length > 30 ||
        input.address.trim().length > 500 ||
        input.nationality.trim().length > 80 ||
        input.ethnicity.trim().length > 80 ||
        input.birthPlace.trim().length > 120 ||
        input.notes.trim().length > 2000;
  }

  bool _areParentsValid(List<StudentParentContact> parents) {
    for (final p in parents) {
      if (p.fullName.trim().isEmpty) return false;
      if (!isValidVietnamPhone(p.phone)) return false;
    }
    return true;
  }
}
