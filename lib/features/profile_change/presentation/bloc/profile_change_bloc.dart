import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/usecases/create_profile_change_request_usecase.dart';
import '../../domain/usecases/get_profile_change_requests_usecase.dart';
import 'profile_change_event.dart';
import 'profile_change_state.dart';

/// Bloc quản lý danh sách và tạo mới Yêu cầu chỉnh sửa hồ sơ học sinh (`P1-02`).
class ProfileChangeBloc extends Bloc<ProfileChangeEvent, ProfileChangeState> {
  ProfileChangeBloc({this.getRequestsUseCase, this.createRequestUseCase})
    : super(const ProfileChangeState()) {
    on<ProfileChangeRequestsRequested>(_onRequestsRequested);
    on<ProfileChangeRequestSubmitted>(_onRequestSubmitted);
  }

  final GetProfileChangeRequestsUseCase? getRequestsUseCase;
  final CreateProfileChangeRequestUseCase? createRequestUseCase;

  /// Tải danh sách yêu cầu chỉnh sửa hồ sơ theo `studentId`, xóa danh sách cũ nếu đổi con.
  Future<void> _onRequestsRequested(
    ProfileChangeRequestsRequested event,
    Emitter<ProfileChangeState> emit,
  ) async {
    final useCase = getRequestsUseCase;
    if (useCase == null) return;

    final nextGen = state.requestGeneration + 1;
    final switchingChild = state.activeStudentId != event.studentId;

    emit(
      state.copyWith(
        status: ProfileChangeStatus.loading,
        activeStudentId: event.studentId,
        requests: switchingChild ? const [] : state.requests,
        requestGeneration: nextGen,
        clearError: true,
        clearAction: true,
      ),
    );

    try {
      final list = await useCase(
        GetProfileChangeRequestsParams(studentId: event.studentId),
      );
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: list.isEmpty
              ? ProfileChangeStatus.empty
              : ProfileChangeStatus.success,
          requests: list,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: ProfileChangeStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Kiểm tra hợp lệ các trường thay đổi và gửi yêu cầu cập nhật hồ sơ lên máy chủ.
  Future<void> _onRequestSubmitted(
    ProfileChangeRequestSubmitted event,
    Emitter<ProfileChangeState> emit,
  ) async {
    final useCase = createRequestUseCase;
    if (useCase == null || state.isSubmitting) return;

    final changes = <String, dynamic>{
      if (event.address.trim().isNotEmpty) 'address': event.address.trim(),
      if (event.allergies.trim().isNotEmpty)
        'allergies': event.allergies.trim(),
      if (event.disease.trim().isNotEmpty) 'disease': event.disease.trim(),
      if (event.emergencyContact.trim().isNotEmpty)
        'emergencyContact': event.emergencyContact.trim(),
    };

    if (changes.isEmpty) {
      emit(
        state.copyWith(
          errorMessage:
              'Vui lòng nhập ít nhất một thông tin cần đề xuất cập nhật.',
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
        CreateProfileChangeRequestParams(
          studentId: event.studentId,
          changes: changes,
        ),
      );
      if (emit.isDone) return;

      final updated = [created, ...state.requests];
      emit(
        state.copyWith(
          status: ProfileChangeStatus.success,
          requests: updated,
          isSubmitting: false,
          actionMessage:
              'Đã gửi yêu cầu cập nhật hồ sơ. Nhà trường sẽ phê duyệt trước khi áp dụng.',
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
