import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/usecases/get_students_usecase.dart';
import 'student_list_event.dart';
import 'student_list_state.dart';

/// Bloc quản lý danh sách học sinh, tìm kiếm/phân trang và chọn bé đang theo dõi.
///
/// Áp dụng bộ đếm `_requestGeneration` theo quy tắc `R06` để bỏ qua kết quả cũ
/// khi Giáo viên đổi lớp hoặc gõ tìm kiếm liên tục.
class StudentListBloc extends Bloc<StudentListEvent, StudentListState> {
  StudentListBloc({required this._getStudentsUseCase})
    : super(const StudentListState()) {
    on<StudentListRequested>(_onStudentListRequested);
    on<StudentListNextPageRequested>(_onNextPageRequested);
    on<ActiveChildSelected>(_onActiveChildSelected);
  }

  final GetStudentsUseCase _getStudentsUseCase;
  int _requestGeneration = 0;

  /// Tải trang đầu tiên của danh sách học sinh.
  /// Nếu đổi `classroomId`, xóa ngay danh sách học sinh cũ để chống rò rỉ dữ liệu.
  Future<void> _onStudentListRequested(
    StudentListRequested event,
    Emitter<StudentListState> emit,
  ) async {
    final currentGen = ++_requestGeneration;
    final nextClassroomId = event.classroomId ?? state.activeClassroomId;
    final nextSearch = (event.search ?? state.searchQuery).trim();
    final isChangingClassroom = nextClassroomId != state.activeClassroomId;

    emit(
      state.copyWith(
        status: StudentListStatus.loading,
        activeClassroomId: nextClassroomId,
        searchQuery: nextSearch,
        students: isChangingClassroom ? const [] : state.students,
        clearSelectedStudent: isChangingClassroom,
        page: 1,
        isLoadingMore: false,
        clearError: true,
      ),
    );

    try {
      final result = await _getStudentsUseCase(
        GetStudentsParams(
          classroomId: nextClassroomId,
          search: nextSearch.isEmpty ? null : nextSearch,
          page: 1,
          limit: 20,
        ),
      );
      if (emit.isDone || currentGen != _requestGeneration) return;

      if (result.items.isEmpty) {
        emit(
          state.copyWith(
            status: StudentListStatus.empty,
            students: const [],
            clearSelectedStudent: true,
            page: 1,
            totalPages: 1,
            totalCount: 0,
          ),
        );
        return;
      }

      final previousSelectedId = state.selectedStudent?.id;
      final matchedSelected =
          result.items
              .where((item) => item.id == previousSelectedId)
              .firstOrNull ??
          result.items.first;

      emit(
        state.copyWith(
          status: StudentListStatus.success,
          students: result.items,
          selectedStudent: matchedSelected,
          page: result.page,
          totalPages: result.totalPages,
          totalCount: result.total,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          status: StudentListStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Tải thêm trang tiếp theo khi người dùng cuộn xuống cuối danh sách.
  Future<void> _onNextPageRequested(
    StudentListNextPageRequested event,
    Emitter<StudentListState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != StudentListStatus.success) {
      return;
    }

    final currentGen = _requestGeneration;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, clearError: true));

    try {
      final result = await _getStudentsUseCase(
        GetStudentsParams(
          classroomId: state.activeClassroomId,
          search: state.searchQuery.isEmpty ? null : state.searchQuery,
          page: nextPage,
          limit: 20,
        ),
      );
      if (emit.isDone || currentGen != _requestGeneration) return;

      emit(
        state.copyWith(
          students: [...state.students, ...result.items],
          page: result.page,
          totalPages: result.totalPages,
          totalCount: result.total,
          isLoadingMore: false,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(isLoadingMore: false, errorMessage: error.userMessage),
      );
    }
  }

  /// Cập nhật bé đang được Phụ huynh chọn xem.
  void _onActiveChildSelected(
    ActiveChildSelected event,
    Emitter<StudentListState> emit,
  ) {
    emit(state.copyWith(selectedStudent: event.student));
  }
}
