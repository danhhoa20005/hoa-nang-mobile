import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../../../core/utils/school_date_utils.dart';
import '../../../../students/domain/entities/student_summary.dart';
import '../../../../students/domain/usecases/get_students_usecase.dart';
import '../../../domain/entities/attendance_draft_item.dart';
import '../../../domain/entities/attendance_record.dart';
import '../../../domain/usecases/get_class_attendance_usecase.dart';
import '../../../domain/usecases/submit_bulk_attendance_usecase.dart';
import '../../../domain/usecases/update_attendance_record_usecase.dart';
import 'class_attendance_event.dart';
import 'class_attendance_state.dart';

/// Bloc quản lý điểm danh lớp hằng ngày dành cho Giáo viên.
class ClassAttendanceBloc
    extends Bloc<ClassAttendanceEvent, ClassAttendanceState> {
  ClassAttendanceBloc({
    required this.getClassAttendanceUseCase,
    required this.submitBulkAttendanceUseCase,
    required this.updateAttendanceRecordUseCase,
    this.getStudentsUseCase,
  }) : super(const ClassAttendanceState()) {
    on<ClassAttendanceStarted>(_onStarted);
    on<ClassAttendanceDateChanged>(_onDateChanged);
    on<ClassAttendanceStudentStatusChanged>(_onStudentStatusChanged);
    on<ClassAttendanceStudentNoteChanged>(_onStudentNoteChanged);
    on<ClassAttendanceSubmitted>(_onSubmitted);
  }

  final GetClassAttendanceUseCase getClassAttendanceUseCase;
  final SubmitBulkAttendanceUseCase submitBulkAttendanceUseCase;
  final UpdateAttendanceRecordUseCase updateAttendanceRecordUseCase;
  final GetStudentsUseCase? getStudentsUseCase;
  int _requestGeneration = 0;

  /// Xử lý khởi tạo hoặc đổi lớp học: xóa ngay dữ liệu cũ và tải điểm danh ngày của lớp.
  Future<void> _onStarted(
    ClassAttendanceStarted event,
    Emitter<ClassAttendanceState> emit,
  ) async {
    final date = (event.date != null && event.date!.isNotEmpty)
        ? event.date!
        : SchoolDateUtils.todayWorkDateKey();
    final roster = event.roster.isNotEmpty ? event.roster : state.roster;
    await _loadClassAttendance(emit, event.classroomId, date, roster);
  }

  /// Xử lý đổi ngày điểm danh: xóa danh sách cũ và nạp dữ liệu điểm danh của ngày mới.
  Future<void> _onDateChanged(
    ClassAttendanceDateChanged event,
    Emitter<ClassAttendanceState> emit,
  ) async {
    if (state.activeClassroomId.isNotEmpty) {
      await _loadClassAttendance(
        emit,
        state.activeClassroomId,
        event.date,
        state.roster,
      );
    }
  }

  /// Cập nhật trạng thái điểm danh của một học sinh trên bảng nháp.
  void _onStudentStatusChanged(
    ClassAttendanceStudentStatusChanged event,
    Emitter<ClassAttendanceState> emit,
  ) => _updateDraftItem(emit, event.studentId, status: event.status);

  /// Cập nhật ghi chú điểm danh của một học sinh trên bảng nháp.
  void _onStudentNoteChanged(
    ClassAttendanceStudentNoteChanged event,
    Emitter<ClassAttendanceState> emit,
  ) => _updateDraftItem(emit, event.studentId, note: event.note);

  void _updateDraftItem(
    Emitter<ClassAttendanceState> emit,
    String studentId, {
    String? status,
    String? note,
  }) {
    final updatedItems = state.items
        .map(
          (i) => i.studentId == studentId
              ? i.copyWith(status: status, note: note)
              : i,
        )
        .toList();
    emit(
      state.copyWith(
        items: updatedItems,
        submissionStatus: ClassAttendanceSubmissionStatus.idle,
        clearMessages: true,
      ),
    );
  }

  /// Gửi lưu điểm danh lớp (`POST /api/attendance/bulk` và `PUT /api/attendance/:id`),
  /// chặn gửi trùng khi đang `submitting`.
  Future<void> _onSubmitted(
    ClassAttendanceSubmitted event,
    Emitter<ClassAttendanceState> emit,
  ) async {
    if (!state.canSubmit) return;
    const submitting = ClassAttendanceSubmissionStatus.submitting;
    emit(state.copyWith(submissionStatus: submitting, clearMessages: true));

    try {
      final newItems = state.items.where((i) => !i.hasExistingRecord).toList();
      final existing = state.items.where((i) => i.hasExistingRecord).toList();
      final savedMap = <String, AttendanceRecord>{};

      if (newItems.isNotEmpty) {
        final p = SubmitBulkAttendanceParams(
          classroomId: state.activeClassroomId,
          attendDate: state.selectedDate,
          items: newItems,
        );
        final created = await submitBulkAttendanceUseCase(p);
        savedMap.addEntries(created.map((r) => MapEntry(r.studentId, r)));
      }
      for (final i in existing) {
        final p = UpdateAttendanceRecordParams(
          recordId: i.existingRecordId!,
          status: i.status,
          note: i.note,
        );
        final updated = await updateAttendanceRecordUseCase(p);
        savedMap[updated.studentId] = updated;
      }
      if (emit.isDone) return;
      final merged = state.items
          .map((i) => i.applySavedRecord(savedMap[i.studentId]))
          .toList();
      emit(
        state.copyWith(
          items: merged,
          submissionStatus: ClassAttendanceSubmissionStatus.success,
          successMessage: 'Đã lưu điểm danh lớp thành công.',
        ),
      );
    } on AppException catch (e) {
      if (!emit.isDone) {
        const fail = ClassAttendanceSubmissionStatus.failure;
        emit(
          state.copyWith(submissionStatus: fail, errorMessage: e.userMessage),
        );
      }
    }
  }

  Future<void> _loadClassAttendance(
    Emitter<ClassAttendanceState> emit,
    String classroomId,
    String date,
    List<StudentSummary> initialRoster,
  ) async {
    final currentGen = ++_requestGeneration;
    emit(
      ClassAttendanceState(
        activeClassroomId: classroomId,
        selectedDate: date,
        roster: initialRoster,
        loadStatus: ClassAttendanceLoadStatus.loading,
        requestGeneration: currentGen,
      ),
    );
    try {
      var roster = initialRoster;
      if (roster.isEmpty && getStudentsUseCase != null) {
        final p = GetStudentsParams(classroomId: classroomId, limit: 100);
        roster = (await getStudentsUseCase!(p)).items;
      }
      final records = await getClassAttendanceUseCase(
        GetClassAttendanceParams(classroomId: classroomId, date: date),
      );
      if (emit.isDone || currentGen != _requestGeneration) return;
      final map = {for (final r in records) r.studentId: r};
      final items = roster.isEmpty
          ? records.map(AttendanceDraftItem.fromRecord).toList()
          : roster
                .map(
                  (s) => AttendanceDraftItem(
                    studentId: s.id,
                    studentName: s.fullName,
                    studentCode: s.studentCode,
                    status: map[s.id]?.status ?? 'present',
                    note: map[s.id]?.note ?? '',
                    existingRecordId: map[s.id]?.id,
                  ),
                )
                .toList();
      final status = items.isEmpty
          ? ClassAttendanceLoadStatus.empty
          : ClassAttendanceLoadStatus.success;
      emit(
        state.copyWith(
          roster: roster,
          items: items,
          loadStatus: status,
          clearMessages: true,
        ),
      );
    } on AppException catch (e) {
      if (!emit.isDone && currentGen == _requestGeneration) {
        emit(
          state.copyWith(
            loadStatus: ClassAttendanceLoadStatus.failure,
            errorMessage: e.userMessage,
          ),
        );
      }
    }
  }
}
