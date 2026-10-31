import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/entities/teacher_evaluation.dart';
import '../../../domain/usecases/create_teacher_evaluation_usecase.dart';
import '../../../domain/usecases/get_evaluation_context_usecase.dart';
import 'teacher_evaluation_event.dart';
import 'teacher_evaluation_state.dart';

/// Bloc quản lý ngữ cảnh kỳ đánh giá và gửi phiếu đánh giá Giáo viên chủ nhiệm (`P1-03`).
class TeacherEvaluationBloc
    extends Bloc<TeacherEvaluationEvent, TeacherEvaluationState> {
  TeacherEvaluationBloc({
    required this.getContextUseCase,
    required this.createEvaluationUseCase,
  }) : super(const TeacherEvaluationState()) {
    on<TeacherEvaluationContextRequested>(_onContextRequested);
    on<TeacherEvaluationRatingChanged>(_onRatingChanged);
    on<TeacherEvaluationSubmitted>(_onSubmitted);
  }

  final GetEvaluationContextUseCase getContextUseCase;
  final CreateTeacherEvaluationUseCase createEvaluationUseCase;

  /// Tải ngữ cảnh kỳ đánh giá giáo viên theo `studentId`, chống rò rỉ dữ liệu bằng `requestGeneration`.
  Future<void> _onContextRequested(
    TeacherEvaluationContextRequested event,
    Emitter<TeacherEvaluationState> emit,
  ) async {
    final nextGen = state.requestGeneration + 1;
    final switchingChild = state.activeStudentId != event.studentId;

    emit(
      state.copyWith(
        status: TeacherEvaluationStatus.loading,
        activeStudentId: event.studentId,
        eligibleTargets: switchingChild ? const [] : state.eligibleTargets,
        evaluations: switchingChild ? const [] : state.evaluations,
        requestGeneration: nextGen,
        clearError: true,
        clearAction: true,
      ),
    );

    try {
      final ctx = await getContextUseCase(
        GetEvaluationContextParams(studentId: event.studentId),
      );
      if (emit.isDone || state.requestGeneration != nextGen) return;

      final filteredTargets = ctx.eligibleTargets
          .where(
            (t) => event.studentId.isEmpty || t.studentId == event.studentId,
          )
          .toList();
      final filteredEvals = ctx.evaluations
          .where(
            (e) => event.studentId.isEmpty || e.studentId == event.studentId,
          )
          .toList();

      final isEmpty = filteredTargets.isEmpty && filteredEvals.isEmpty;
      emit(
        state.copyWith(
          status: isEmpty
              ? TeacherEvaluationStatus.empty
              : TeacherEvaluationStatus.success,
          currentPeriod: ctx.currentPeriod,
          eligibleTargets: filteredTargets,
          evaluations: filteredEvals,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: TeacherEvaluationStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Cập nhật điểm sao (1..5) cho tiêu chí được chọn.
  void _onRatingChanged(
    TeacherEvaluationRatingChanged event,
    Emitter<TeacherEvaluationState> emit,
  ) {
    final safeRating = event.rating.clamp(1, 5);
    switch (event.criterion) {
      case 'care':
        emit(state.copyWith(careRating: safeRating, clearError: true));
      case 'teaching':
        emit(state.copyWith(teachingRating: safeRating, clearError: true));
      case 'communication':
        emit(state.copyWith(communicationRating: safeRating, clearError: true));
      case 'overall':
        emit(state.copyWith(overallRating: safeRating, clearError: true));
    }
  }

  /// Gửi phiếu đánh giá giáo viên chủ nhiệm, chặn gửi trùng bằng `isSubmitting`.
  Future<void> _onSubmitted(
    TeacherEvaluationSubmitted event,
    Emitter<TeacherEvaluationState> emit,
  ) async {
    if (state.isSubmitting) return;

    if (event.period.trim().isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'Hiện chưa có kỳ đánh giá nào đang mở cho lớp của bé.',
        ),
      );
      return;
    }

    if (event.feedback.trim().length > 2000) {
      emit(
        state.copyWith(errorMessage: 'Góp ý không được vượt quá 2000 ký tự.'),
      );
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );

    try {
      final created = await createEvaluationUseCase(
        CreateTeacherEvaluationParams(
          studentId: event.studentId,
          teacherId: event.teacherId,
          period: event.period,
          careRating: state.careRating,
          teachingRating: state.teachingRating,
          communicationRating: state.communicationRating,
          overallRating: state.overallRating,
          feedback: event.feedback.trim(),
        ),
      );
      if (emit.isDone) return;

      final updatedTargets = state.eligibleTargets.map((t) {
        if (t.studentId == event.studentId && t.teacherId == event.teacherId) {
          return EligibleEvaluationTarget(
            studentId: t.studentId,
            studentName: t.studentName,
            className: t.className,
            teacherId: t.teacherId,
            teacherName: t.teacherName,
            currentPeriod: t.currentPeriod,
            alreadyEvaluated: true,
          );
        }
        return t;
      }).toList();

      emit(
        state.copyWith(
          status: TeacherEvaluationStatus.success,
          eligibleTargets: updatedTargets,
          evaluations: [created, ...state.evaluations],
          isSubmitting: false,
          actionMessage:
              'Đã gửi phiếu đánh giá giáo viên chủ nhiệm thành công.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSubmitting: false, errorMessage: error.userMessage),
      );
    }
  }
}
