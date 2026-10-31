import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/usecases/create_parent_feedback_usecase.dart';
import '../../../domain/usecases/get_parent_feedbacks_usecase.dart';
import 'parent_feedback_event.dart';
import 'parent_feedback_state.dart';

/// Bloc quản lý danh sách và tạo mới Phản hồi Phụ huynh gửi nhà trường (`P1-03`).
class ParentFeedbackBloc
    extends Bloc<ParentFeedbackEvent, ParentFeedbackState> {
  ParentFeedbackBloc({this.getFeedbacksUseCase, this.createFeedbackUseCase})
    : super(const ParentFeedbackState()) {
    on<ParentFeedbacksRequested>(_onFeedbacksRequested);
    on<ParentFeedbackCategoryChanged>(_onCategoryChanged);
    on<ParentFeedbackSubmitted>(_onFeedbackSubmitted);
  }

  final GetParentFeedbacksUseCase? getFeedbacksUseCase;
  final CreateParentFeedbackUseCase? createFeedbackUseCase;

  /// Tải danh sách phản hồi của phụ huynh theo `studentId`, xóa danh sách cũ khi đổi con.
  Future<void> _onFeedbacksRequested(
    ParentFeedbacksRequested event,
    Emitter<ParentFeedbackState> emit,
  ) async {
    final useCase = getFeedbacksUseCase;
    if (useCase == null) return;

    final nextGen = state.requestGeneration + 1;
    final switchingChild = state.activeStudentId != event.studentId;

    emit(
      state.copyWith(
        status: ParentFeedbackStatus.loading,
        activeStudentId: event.studentId,
        feedbacks: switchingChild ? const [] : state.feedbacks,
        requestGeneration: nextGen,
        clearError: true,
        clearAction: true,
      ),
    );

    try {
      final list = await useCase(
        GetParentFeedbacksParams(studentId: event.studentId),
      );
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: list.isEmpty
              ? ParentFeedbackStatus.empty
              : ParentFeedbackStatus.success,
          feedbacks: list,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: ParentFeedbackStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Cập nhật nhóm phản hồi được chọn trên biểu mẫu.
  void _onCategoryChanged(
    ParentFeedbackCategoryChanged event,
    Emitter<ParentFeedbackState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category, clearError: true));
  }

  /// Kiểm tra tiêu đề (3–160 ký tự), nội dung (10–3000 ký tự) và gửi phản hồi mới.
  Future<void> _onFeedbackSubmitted(
    ParentFeedbackSubmitted event,
    Emitter<ParentFeedbackState> emit,
  ) async {
    final useCase = createFeedbackUseCase;
    if (useCase == null || state.isSubmitting) return;

    final cleanSubject = event.subject.trim();
    final cleanMessage = event.message.trim();

    if (cleanSubject.length < 3 || cleanSubject.length > 160) {
      emit(
        state.copyWith(
          errorMessage: 'Tiêu đề phản hồi cần từ 3 đến 160 ký tự.',
          clearAction: true,
        ),
      );
      return;
    }

    if (cleanMessage.length < 10 || cleanMessage.length > 3000) {
      emit(
        state.copyWith(
          errorMessage: 'Nội dung phản hồi cần từ 10 đến 3000 ký tự.',
          clearAction: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );

    try {
      final created = await useCase(
        CreateParentFeedbackParams(
          studentId: event.studentId,
          category: state.selectedCategory,
          subject: cleanSubject,
          message: cleanMessage,
        ),
      );
      if (emit.isDone) return;

      emit(
        state.copyWith(
          status: ParentFeedbackStatus.success,
          feedbacks: [created, ...state.feedbacks],
          isSubmitting: false,
          actionMessage: 'Đã gửi phản hồi riêng tới Ban quản lý nhà trường.',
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
