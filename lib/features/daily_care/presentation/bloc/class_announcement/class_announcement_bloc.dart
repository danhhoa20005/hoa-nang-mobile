import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import '../../../domain/usecases/create_class_announcement_usecase.dart';
import '../../../domain/usecases/get_class_announcements_usecase.dart';
import 'class_announcement_event.dart';
import 'class_announcement_state.dart';

/// Bloc quản lý danh sách và tác vụ tạo mới Thông báo lớp học.
///
/// Áp dụng `requestGeneration` (R06) để xóa dữ liệu cũ khi đổi lớp và kiểm tra
/// giới hạn độ dài `title` (≤ 160), `content` (≤ 2000) theo chuẩn máy chủ.
class ClassAnnouncementBloc
    extends Bloc<ClassAnnouncementEvent, ClassAnnouncementState> {
  ClassAnnouncementBloc({
    this.getClassAnnouncementsUseCase,
    this.createClassAnnouncementUseCase,
    String? initialClassroomId,
  }) : super(ClassAnnouncementState(activeClassroomId: initialClassroomId)) {
    on<ClassAnnouncementsRequested>(_onAnnouncementsRequested);
    on<ClassAnnouncementDraftChanged>(_onDraftChanged);
    on<ClassAnnouncementSubmitted>(_onSubmitted);
  }

  final GetClassAnnouncementsUseCase? getClassAnnouncementsUseCase;
  final CreateClassAnnouncementUseCase? createClassAnnouncementUseCase;
  int _requestGeneration = 0;

  /// Xử lý tải danh sách thông báo lớp:
  /// 1. Tăng `_requestGeneration` và xóa ngay danh sách cũ để chống rò rỉ dữ liệu.
  /// 2. Gọi [getClassAnnouncementsUseCase] và bỏ qua kết quả nếu thuộc thế hệ truy vấn cũ.
  /// 3. Phát trạng thái `success`, `empty` hoặc `failure` kèm thông báo tiếng Việt.
  Future<void> _onAnnouncementsRequested(
    ClassAnnouncementsRequested event,
    Emitter<ClassAnnouncementState> emit,
  ) async {
    final nextClassId = (event.classroomId ?? state.activeClassroomId)?.trim();
    final currentGen = ++_requestGeneration;

    emit(
      state.copyWith(
        loadStatus: ClassAnnouncementLoadStatus.loading,
        activeClassroomId: nextClassId,
        requestGeneration: currentGen,
        announcements: const [],
        clearError: true,
      ),
    );

    if (getClassAnnouncementsUseCase == null) return;

    try {
      final items = await getClassAnnouncementsUseCase!(
        classroomId: nextClassId,
      );
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          loadStatus: items.isEmpty
              ? ClassAnnouncementLoadStatus.empty
              : ClassAnnouncementLoadStatus.success,
          announcements: items,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          loadStatus: ClassAnnouncementLoadStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Cập nhật tiêu đề, nội dung hoặc mã lớp trên biểu mẫu tạo thông báo.
  void _onDraftChanged(
    ClassAnnouncementDraftChanged event,
    Emitter<ClassAnnouncementState> emit,
  ) {
    emit(
      state.copyWith(
        activeClassroomId: event.classroomId,
        title: event.title,
        content: event.content,
        submissionStatus: ClassAnnouncementSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Xử lý gửi yêu cầu tạo thông báo lớp mới:
  /// 1. Chặn gửi trùng khi đang `submitting`.
  /// 2. Kiểm tra `title` (1–160 ký tự) và `content` (1–2000 ký tự).
  /// 3. Gọi [createClassAnnouncementUseCase] và cập nhật danh sách thông báo khi thành công.
  Future<void> _onSubmitted(
    ClassAnnouncementSubmitted event,
    Emitter<ClassAnnouncementState> emit,
  ) async {
    if (state.submissionStatus ==
        ClassAnnouncementSubmissionStatus.submitting) {
      return;
    }

    final classroomId = (state.activeClassroomId ?? '').trim();
    final trimmedTitle = state.title.trim();
    final trimmedContent = state.content.trim();

    if (classroomId.isEmpty || trimmedTitle.isEmpty || trimmedContent.isEmpty) {
      return emit(
        state.copyWith(
          submissionStatus: ClassAnnouncementSubmissionStatus.failure,
          errorMessage: 'Vui lòng nhập đầy đủ tiêu đề và nội dung thông báo.',
        ),
      );
    }

    if (trimmedTitle.length > ClassAnnouncementState.maxTitleLength ||
        trimmedContent.length > ClassAnnouncementState.maxContentLength) {
      return emit(
        state.copyWith(
          submissionStatus: ClassAnnouncementSubmissionStatus.failure,
          errorMessage:
              'Tiêu đề tối đa 160 ký tự và nội dung tối đa 2000 ký tự.',
        ),
      );
    }

    if (createClassAnnouncementUseCase == null) return;

    emit(
      state.copyWith(
        submissionStatus: ClassAnnouncementSubmissionStatus.submitting,
        clearError: true,
      ),
    );

    try {
      final created = await createClassAnnouncementUseCase!(
        CreateClassAnnouncementParams(
          classroomId: classroomId,
          title: trimmedTitle,
          content: trimmedContent,
        ),
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submissionStatus: ClassAnnouncementSubmissionStatus.success,
          announcements: [created, ...state.announcements],
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submissionStatus: ClassAnnouncementSubmissionStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }
}
