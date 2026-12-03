part of 'guard_gate_pickup_bloc.dart';

/// Xử lý nhóm sự kiện bàn giao trẻ (confirm / direct-handover / undo),
/// giải mã QR và tạo/xác thực OTP đón hộ cho [GuardGatePickupBloc].
extension _GuardGateActionHandlers on GuardGatePickupBloc {
  Failure? _validateVerification({
    required bool identityVerified,
    required bool requiresPhoto,
    required bool photoCompared,
    required bool requiresVehicle,
    required bool vehicleCompared,
  }) {
    if (!identityVerified) {
      return const ValidationFailure(message: 'Vui lòng xác nhận đã đối chiếu danh tính người đón trước khi bàn giao.');
    }
    if (requiresPhoto && !photoCompared) {
      return const ValidationFailure(message: 'Vui lòng đối chiếu ảnh người đón trước khi bàn giao.');
    }
    if (requiresVehicle && !vehicleCompared) {
      return const ValidationFailure(message: 'Vui lòng đối chiếu phương tiện và biển số trước khi bàn giao.');
    }
    return null;
  }

  Future<void> _handlePickupConfirmed(GuardGatePickupConfirmed event, Emitter<GuardGatePickupState> emit) async {
    final validationError = _validateVerification(
      identityVerified: event.identityVerified,
      requiresPhoto: event.requiresPhoto,
      photoCompared: event.photoCompared,
      requiresVehicle: event.requiresVehicle,
      vehicleCompared: event.vehicleCompared,
    );
    if (validationError != null) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: validationError));
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }

    final dateKey = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.confirmPickup(
      ConfirmGuardPickupParams(
        pickupId: event.pickupId,
        identityVerified: event.identityVerified,
        photoCompared: event.photoCompared,
        vehicleCompared: event.vehicleCompared,
        confirmationNote: event.confirmationNote,
        forceAbsentHandover: event.forceAbsentHandover,
      ),
    );
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f, 'xác nhận bàn giao trẻ'), (confirmed) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã xác nhận bàn giao bé ${confirmed.studentName} cho ${confirmed.picker.fullName}.',
          clearQrResult: true,
          clearVerifiedOtpPickup: true,
          clearUnknownOutcome: true,
        ),
      );
      await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _handleDirectHandover(GuardGateDirectHandoverSubmitted event, Emitter<GuardGatePickupState> emit) async {
    final validationError = _validateVerification(
      identityVerified: event.identityVerified,
      requiresPhoto: event.requiresPhoto,
      photoCompared: event.photoCompared,
      requiresVehicle: event.requiresVehicle,
      vehicleCompared: event.vehicleCompared,
    );
    if (validationError != null) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: validationError));
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }

    final dateKey = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.directHandover(
      GuardDirectHandoverParams(
        studentId: event.studentId,
        pickupDate: dateKey,
        identityVerified: event.identityVerified,
        pickerKey: event.pickerKey,
        pickerId: event.pickerId,
        pickerFullName: event.pickerFullName,
        pickerPhone: event.pickerPhone,
        pickerRelationship: event.pickerRelationship,
        photoCompared: event.photoCompared,
        vehicleCompared: event.vehicleCompared,
        otpId: event.otpId,
        note: event.note,
        forceAbsentHandover: event.forceAbsentHandover,
      ),
    );
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f, 'bàn giao trực tiếp bé ${event.studentName}'), (
      record,
    ) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã bàn giao trực tiếp bé ${event.studentName} cho ${record.picker.fullName}.',
          clearUnknownOutcome: true,
        ),
      );
      await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _handleUndoHandover(GuardGateUndoHandoverSubmitted event, Emitter<GuardGatePickupState> emit) async {
    if (event.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(message: 'Vui lòng nhập lý do hoàn tác bàn giao.'),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    final dateKey = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.undoHandover(pickupId: event.pickupId, reason: event.reason);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f, 'hoàn tác bàn giao trẻ'), (reverted) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã hoàn tác bàn giao của bé ${reverted.studentName}.',
          clearUnknownOutcome: true,
        ),
      );
      await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _handleQrResolved(GuardGateQrResolved event, Emitter<GuardGatePickupState> emit) async {
    final code = event.code.trim();
    if (code.isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(message: 'Vui lòng nhập hoặc dán mã QR trước khi kiểm tra.'),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearFeedback: true,
        clearQrResult: true,
      ),
    );
    final res = await _repo.resolveQrCode(code);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)),
      (result) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          qrResult: result,
          feedbackMessage: result.isPickup
              ? 'Mã QR hợp lệ — lịch đón bé ${result.pickup!.studentName}.'
              : 'Mã QR hợp lệ — hồ sơ bé ${result.studentName}.',
        ),
      ),
    );
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
  }

  Future<void> _handleOtpRequested(GuardGateOtpRequested event, Emitter<GuardGatePickupState> emit) async {
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearFeedback: true,
        clearVerifiedOtpPickup: true,
      ),
    );
    final res = await _repo.requestPickupOtp(event.params);
    if (emit.isDone) return;
    res.fold(
      (f) => _emitWriteFailure(emit, f, 'gửi mã OTP đón hộ'),
      (challenge) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          otpChallenge: challenge,
          clearUnknownOutcome: true,
          feedbackMessage: challenge.message.isNotEmpty
              ? challenge.message
              : 'Đã gửi mã OTP 6 chữ số tới tài khoản phụ huynh.',
        ),
      ),
    );
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
  }

  Future<void> _handleOtpVerified(GuardGateOtpVerified event, Emitter<GuardGatePickupState> emit) async {
    final otp = event.otp.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(message: 'Mã OTP phải gồm đúng 6 chữ số.'),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    final dateKey = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.verifyPickupOtp(challengeId: event.challengeId, otp: otp);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f, 'xác thực mã OTP đón hộ'), (record) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          verifiedOtpPickup: record,
          clearOtpChallenge: true,
          clearUnknownOutcome: true,
          feedbackMessage: 'OTP hợp lệ — sẵn sàng đối chiếu & bàn giao bé ${record.studentName}.',
        ),
      );
      await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
