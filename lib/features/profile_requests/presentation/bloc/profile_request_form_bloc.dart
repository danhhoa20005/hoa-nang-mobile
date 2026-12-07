import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/profile_change_request.dart';
import '../../domain/usecases/profile_request_usecases.dart';

part 'profile_request_form_event.dart';
part 'profile_request_form_state.dart';

/// BLoC tạo yêu cầu cập nhật hồ sơ: điền trước từ [GetStudentDetail] và chỉ gửi
/// trường người dùng thực sự thay đổi với `droppable()` chống gửi đúp.
class ProfileRequestFormBloc extends Bloc<ProfileRequestFormEvent, ProfileRequestFormState> {
  ProfileRequestFormBloc({
    required GetStudentDetail getStudentDetail,
    required CreateProfileChangeRequest createRequest,
  }) : _getStudentDetail = getStudentDetail,
       _createRequest = createRequest,
       super(const ProfileRequestFormState()) {
    on<ProfileRequestFormStarted>(_onStarted, transformer: restartable());
    on<ProfileRequestFormReconcileRequested>(_onReconcile, transformer: restartable());
    on<ProfileRequestFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  final GetStudentDetail _getStudentDetail;
  final CreateProfileChangeRequest _createRequest;
  Cancellation? _prefillCancellation;
  int _generation = 0;

  Future<void> _onStarted(ProfileRequestFormStarted event, Emitter<ProfileRequestFormState> emit) async {
    _prefillCancellation?.cancel();
    final cancellation = Cancellation();
    _prefillCancellation = cancellation;
    final gen = ++_generation;

    emit(ProfileRequestFormState(prefillStatus: LoadStatus.loading, studentId: event.studentId));

    final result = await _getStudentDetail(event.studentId, cancellation: cancellation);
    if (emit.isDone ||
        isClosed ||
        cancellation.isCancelled ||
        _generation != gen ||
        state.studentId != event.studentId) {
      return;
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        // NOTE: Không chặn phụ huynh gửi yêu cầu nếu lỗi tải hồ sơ gốc; báo cảnh báo nhẹ.
        emit(
          ProfileRequestFormState(
            prefillStatus: LoadStatus.failure,
            studentId: event.studentId,
            prefillFailure: failure,
          ),
        );
      },
      (detail) {
        emit(ProfileRequestFormState(prefillStatus: LoadStatus.success, studentId: event.studentId, baseline: detail));
      },
    );
  }

  Future<void> _onReconcile(ProfileRequestFormReconcileRequested event, Emitter<ProfileRequestFormState> emit) async {
    _prefillCancellation?.cancel();
    final cancellation = Cancellation();
    _prefillCancellation = cancellation;
    final gen = ++_generation;

    final result = await _getStudentDetail(event.studentId, cancellation: cancellation);
    if (emit.isDone ||
        isClosed ||
        cancellation.isCancelled ||
        _generation != gen ||
        state.studentId != event.studentId) {
      return;
    }
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure));
      },
      (detail) => emit(
        state.copyWith(
          prefillStatus: LoadStatus.success,
          baseline: detail,
          clearPrefillFailure: true,
          submitStatus: SubmitStatus.idle,
          clearSubmitFailure: true,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(ProfileRequestFormSubmitted event, Emitter<ProfileRequestFormState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.submitStatus == SubmitStatus.success) return;
    final submittedStudentId = state.studentId;
    // SECURITY: Chặn event submit cũ của trẻ trước sau khi đã chuyển sang trẻ khác.
    if (submittedStudentId != null && submittedStudentId != event.studentId) return;

    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));

    final fullName = event.input.fullName.trim();
    if (fullName.isNotEmpty && (fullName.length < 2 || fullName.length > ProfileChangeWhitelist.maxFullNameLength)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_FULL_NAME'),
        ),
      );
      return;
    }

    final gender = event.input.gender.trim().toLowerCase();
    if (gender.isNotEmpty &&
        gender != (state.baseline?.summary.gender.trim().toLowerCase() ?? '') &&
        !ProfileChangeWhitelist.validGenders.contains(gender)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_GENDER'),
        ),
      );
      return;
    }

    final bloodType = event.input.bloodType.trim().toUpperCase();
    if (!ProfileChangeWhitelist.validBloodTypes.contains(bloodType)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_BLOOD_TYPE'),
        ),
      );
      return;
    }

    if (event.input.authorizedPickers.length > ProfileChangeWhitelist.maxPickers ||
        event.input.authorizedPickers.any(
          (p) =>
              p.fullName.trim().isEmpty ||
              p.vehicleType.trim().length > ProfileChangeWhitelist.maxVehicleTypeLength ||
              p.vehiclePlate.trim().length > ProfileChangeWhitelist.maxVehiclePlateLength,
        )) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_PICKERS'),
        ),
      );
      return;
    }

    final changes = buildProfileChangesDiff(
      input: event.input,
      baseline: state.studentId == event.studentId ? state.baseline : null,
    );
    if (changes.isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'NO_CHANGES'),
        ),
      );
      return;
    }

    final gen = _generation;
    final result = await _createRequest(studentId: event.studentId, changes: changes);
    // SECURITY: Không phát kết quả submit của trẻ cũ nếu phụ huynh đã chuyển trẻ hoặc BLoC đã đóng.
    if (emit.isDone || isClosed || _generation != gen || state.studentId != submittedStudentId) return;

    result.fold(
      (failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure)),
      (_) => emit(state.copyWith(submitStatus: SubmitStatus.success, clearSubmitFailure: true)),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _prefillCancellation?.cancel();
    return super.close();
  }
}
