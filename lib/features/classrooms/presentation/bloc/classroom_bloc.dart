import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/usecases/get_assigned_classrooms_usecase.dart';
import '../../domain/usecases/get_classroom_detail_usecase.dart';
import 'classroom_event.dart';
import 'classroom_state.dart';

/// Bloc quản lý danh sách lớp được phân công và lớp đang chọn của Giáo viên.
class ClassroomBloc extends Bloc<ClassroomEvent, ClassroomState> {
  ClassroomBloc({
    required this.getAssignedClassroomsUseCase,
    this.getClassroomDetailUseCase,
  }) : super(const ClassroomState()) {
    on<AssignedClassroomsRequested>(_onAssignedClassroomsRequested);
    on<ActiveClassroomSelected>(_onActiveClassroomSelected);
  }

  final GetAssignedClassroomsUseCase getAssignedClassroomsUseCase;
  final GetClassroomDetailUseCase? getClassroomDetailUseCase;
  int _requestGeneration = 0;

  /// Tải danh sách lớp học được phân công cho tài khoản giáo viên hiện tại.
  Future<void> _onAssignedClassroomsRequested(
    AssignedClassroomsRequested event,
    Emitter<ClassroomState> emit,
  ) async {
    final currentGen = ++_requestGeneration;
    emit(state.copyWith(status: ClassroomStatus.loading, clearError: true));

    try {
      final classrooms = await getAssignedClassroomsUseCase();
      if (emit.isDone || currentGen != _requestGeneration) return;

      if (classrooms.isEmpty) {
        emit(
          state.copyWith(
            status: ClassroomStatus.empty,
            classrooms: const [],
            clearSelectedClassroom: true,
          ),
        );
        return;
      }

      final previousSelectedId = state.selectedClassroom?.id;
      var matchedSelected =
          classrooms
              .where((item) => item.id == previousSelectedId)
              .firstOrNull ??
          classrooms.first;

      if (getClassroomDetailUseCase != null && matchedSelected.id.isNotEmpty) {
        try {
          matchedSelected = await getClassroomDetailUseCase!(
            matchedSelected.id,
          );
        } on AppException {
          // Giữ nguyên thông tin tóm tắt lớp nếu truy vấn chi tiết lớp gặp lỗi tạm thời.
        }
      }
      if (emit.isDone || currentGen != _requestGeneration) return;

      final updatedList = classrooms
          .map((c) => c.id == matchedSelected.id ? matchedSelected : c)
          .toList();

      emit(
        state.copyWith(
          status: ClassroomStatus.success,
          classrooms: updatedList,
          selectedClassroom: matchedSelected,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          status: ClassroomStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Đổi lớp học đang chọn thao tác của Giáo viên và làm mới chi tiết lớp nếu có.
  Future<void> _onActiveClassroomSelected(
    ActiveClassroomSelected event,
    Emitter<ClassroomState> emit,
  ) async {
    final currentGen = ++_requestGeneration;
    var selected = event.classroom;
    emit(state.copyWith(selectedClassroom: selected, clearError: true));

    if (getClassroomDetailUseCase != null && selected.id.isNotEmpty) {
      try {
        selected = await getClassroomDetailUseCase!(selected.id);
        if (emit.isDone || currentGen != _requestGeneration) return;
        final updatedList = state.classrooms
            .map((c) => c.id == selected.id ? selected : c)
            .toList();
        emit(
          state.copyWith(classrooms: updatedList, selectedClassroom: selected),
        );
      } on AppException {
        // Giữ nguyên lớp đã chọn nếu không tải thêm được chi tiết.
      }
    }
  }
}
