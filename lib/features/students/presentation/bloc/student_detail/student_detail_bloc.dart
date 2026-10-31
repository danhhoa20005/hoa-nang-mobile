import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/entities/student_transfer_record.dart';
import '../../../domain/usecases/get_student_detail_usecase.dart';
import '../../../domain/usecases/get_student_transfer_history_usecase.dart';
import '../../../domain/usecases/update_student_teacher_note_usecase.dart';
import 'student_detail_event.dart';
import 'student_detail_state.dart';

/// Bloc quản lý màn hình Hồ sơ chi tiết Học sinh và Lịch sử chuyển lớp.
class StudentDetailBloc extends Bloc<StudentDetailEvent, StudentDetailState> {
  StudentDetailBloc({
    required this._getStudentDetailUseCase,
    required this._getStudentTransferHistoryUseCase,
    required this._updateStudentTeacherNoteUseCase,
  }) : super(const StudentDetailState()) {
    on<StudentDetailRequested>(_onDetailRequested);
    on<StudentTeacherNoteSubmitted>(_onTeacherNoteSubmitted);
  }

  final GetStudentDetailUseCase _getStudentDetailUseCase;
  final GetStudentTransferHistoryUseCase _getStudentTransferHistoryUseCase;
  final UpdateStudentTeacherNoteUseCase _updateStudentTeacherNoteUseCase;
  int _requestGeneration = 0;

  /// Tải hồ sơ chi tiết kèm lịch sử chuyển lớp của học sinh.
  /// Xóa dữ liệu của học sinh trước nếu đổi `studentId`.
  Future<void> _onDetailRequested(
    StudentDetailRequested event,
    Emitter<StudentDetailState> emit,
  ) async {
    final currentGen = ++_requestGeneration;
    final isDifferentStudent = state.activeStudentId != event.studentId;

    emit(
      state.copyWith(
        status: StudentDetailStatus.loading,
        activeStudentId: event.studentId,
        clearDetail: isDifferentStudent,
        transferHistory: isDifferentStudent ? const [] : state.transferHistory,
        clearFeedback: true,
        clearError: true,
      ),
    );

    try {
      final detail = await _getStudentDetailUseCase(event.studentId);
      if (emit.isDone || currentGen != _requestGeneration) return;

      List<StudentTransferRecord> history = const [];
      try {
        history = await _getStudentTransferHistoryUseCase(event.studentId);
      } on AppException {
        // Không làm hỏng toàn bộ trang hồ sơ nếu lịch sử chuyển lớp không tải được.
        history = const [];
      }
      if (emit.isDone || currentGen != _requestGeneration) return;

      emit(
        state.copyWith(
          status: StudentDetailStatus.success,
          detail: detail,
          transferHistory: history,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          status: StudentDetailStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Xử lý khi Giáo viên lưu ghi chú mới cho học sinh (`PUT /api/students/:id`).
  Future<void> _onTeacherNoteSubmitted(
    StudentTeacherNoteSubmitted event,
    Emitter<StudentDetailState> emit,
  ) async {
    final studentId = state.activeStudentId;
    if (studentId == null || state.isSavingNote) return;

    emit(
      state.copyWith(isSavingNote: true, clearFeedback: true, clearError: true),
    );

    try {
      final updated = await _updateStudentTeacherNoteUseCase(
        UpdateStudentTeacherNoteParams(
          studentId: studentId,
          notes: event.notes,
        ),
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          detail: updated,
          isSavingNote: false,
          feedbackMessage: 'Đã lưu ghi chú học sinh thành công.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSavingNote: false, errorMessage: error.userMessage),
      );
    }
  }
}
