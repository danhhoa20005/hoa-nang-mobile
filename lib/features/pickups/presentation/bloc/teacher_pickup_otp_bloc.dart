import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/usecases/pickup_otp_usecases.dart';

part 'teacher_pickup_otp_event.dart';
part 'teacher_pickup_otp_state.dart';

/// BLoC xử lý luồng đón hộ qua OTP 6 số cho giáo viên (Khoa `011f72c`):
/// 1. Tìm học sinh trong phạm vi lớp (`GET /pickups/students-search?search=`).
/// 2. Gửi yêu cầu OTP 6 số tới phụ huynh (`POST /pickups/pickup-otp`).
/// 3. Xác minh OTP (`POST /pickups/pickup-otp/:id/verify`) → tạo `PickupRecord` trạng thái `scheduled`.
class TeacherPickupOtpBloc extends Bloc<TeacherPickupOtpEvent, TeacherPickupOtpState> {
  TeacherPickupOtpBloc({
    required SearchPickupStudents searchStudents,
    required RequestPickupOtp requestOtp,
    required VerifyPickupOtp verifyOtp,
  }) : _searchStudents = searchStudents,
       _requestOtp = requestOtp,
       _verifyOtp = verifyOtp,
       super(const TeacherPickupOtpState()) {
    on<TeacherPickupOtpSearchChanged>(_onSearch, transformer: restartable());
    on<TeacherPickupOtpStudentSelected>(_onSelected);
    on<TeacherPickupOtpRequested>(_onRequestOtp, transformer: droppable());
    on<TeacherPickupOtpVerified>(_onVerifyOtp, transformer: droppable());
    on<TeacherPickupOtpReset>(
      (_, emit) => emit(
        state.copyWith(
          requestStatus: SubmitStatus.idle,
          verifyStatus: SubmitStatus.idle,
          clearChallenge: true,
          clearVerified: true,
          clearActionFailure: true,
        ),
      ),
    );
  }

  final SearchPickupStudents _searchStudents;
  final RequestPickupOtp _requestOtp;
  final VerifyPickupOtp _verifyOtp;
  Cancellation? _searchCancel;

  Future<void> _onSearch(TeacherPickupOtpSearchChanged event, Emitter<TeacherPickupOtpState> emit) async {
    _searchCancel?.cancel();
    final cancel = _searchCancel = Cancellation();
    emit(state.copyWith(searchStatus: LoadStatus.loading, clearSearchFailure: true));
    final res = await _searchStudents(search: event.query, cancellation: cancel);
    if (emit.isDone || cancel.isCancelled) return;
    res.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(searchStatus: LoadStatus.failure, searchFailure: failure));
      },
      (page) => emit(
        state.copyWith(
          searchStatus: page.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          searchResults: page.items,
          clearSearchFailure: true,
        ),
      ),
    );
  }

  void _onSelected(TeacherPickupOtpStudentSelected event, Emitter<TeacherPickupOtpState> emit) {
    emit(
      state.copyWith(
        selectedStudent: event.student,
        requestStatus: SubmitStatus.idle,
        verifyStatus: SubmitStatus.idle,
        clearChallenge: true,
        clearVerified: true,
        clearActionFailure: true,
      ),
    );
  }

  Future<void> _onRequestOtp(TeacherPickupOtpRequested event, Emitter<TeacherPickupOtpState> emit) async {
    emit(state.copyWith(requestStatus: SubmitStatus.submitting, clearActionFailure: true));
    final res = await _requestOtp(event.params);
    if (emit.isDone) return;
    res.fold(
      (failure) => emit(state.copyWith(requestStatus: SubmitStatus.failure, actionFailure: failure)),
      (challenge) =>
          emit(state.copyWith(requestStatus: SubmitStatus.success, challenge: challenge, clearActionFailure: true)),
    );
  }

  Future<void> _onVerifyOtp(TeacherPickupOtpVerified event, Emitter<TeacherPickupOtpState> emit) async {
    final challengeId = state.challenge?.challengeId ?? '';
    emit(state.copyWith(verifyStatus: SubmitStatus.submitting, clearActionFailure: true));
    final res = await _verifyOtp(challengeId: challengeId, otp: event.otp);
    if (emit.isDone) return;
    res.fold(
      (failure) => emit(state.copyWith(verifyStatus: SubmitStatus.failure, actionFailure: failure)),
      (record) =>
          emit(state.copyWith(verifyStatus: SubmitStatus.success, verifiedRecord: record, clearActionFailure: true)),
    );
  }

  @override
  Future<void> close() {
    _searchCancel?.cancel();
    return super.close();
  }
}
