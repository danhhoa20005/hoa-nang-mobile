part of 'guard_gate_pickup_bloc.dart';

/// Đối soát theo phạm vi thao tác gốc; thay đổi lớp/ngày không được làm mất khóa chưa xác minh.
extension _GuardGateRecovery on GuardGatePickupBloc {
  Failure? _rosterScopeFailure(GuardPickupRoster? roster, String classroomId, String dateKey) {
    if (roster == null) return null;
    if (roster.classroomId != classroomId || roster.pickupDate != dateKey) {
      return const MalformedResponseFailure(message: 'Guard pickup roster scope mismatch');
    }
    return null;
  }

  bool _rejectWrite(Emitter<GuardGatePickupState> emit, String actionLabel, {String? expectedDateKey}) {
    if (state.isSubmitting) return true;
    if (_rejectWhenOutcomeUnknown(emit, actionLabel)) return true;
    final today = SchoolTime.todayKey(_clock());
    final wrongDate =
        state.isReadOnlyDate(today) ||
        (expectedDateKey != null && (expectedDateKey != today || expectedDateKey != state.dateKey));
    if (!wrongDate && state.canMutate(today)) return false;
    emit(
      state.copyWith(
        todayKey: today,
        submitStatus: SubmitStatus.failure,
        submitFailure: wrongDate
            ? const ValidationFailure(code: 'PICKUP_READ_ONLY_DATE')
            : const ConflictFailure(code: 'GUARD_ROSTER_RELOAD_REQUIRED'),
      ),
    );
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
    return true;
  }

  GuardPendingWrite _pendingFor(GuardPendingWriteKind kind, {String studentId = '', String pickupId = ''}) {
    var targetStudent = studentId;
    var classroomId = state.selectedClassroomId;
    for (final item in state.roster?.items ?? const <GuardPickupRosterItem>[]) {
      if (pickupId.isNotEmpty && (item.confirmedPickupId == pickupId || item.scheduledPickup?.id == pickupId)) {
        targetStudent = item.studentId;
      }
    }
    final records = [
      ...state.scheduledPickups,
      if (state.qrResult?.pickup != null) state.qrResult!.pickup!,
      if (state.verifiedOtpPickup != null) state.verifiedOtpPickup!,
    ];
    for (final record in records) {
      if (pickupId.isNotEmpty && record.id == pickupId) {
        targetStudent = record.studentId;
        if (record.classroomId.isNotEmpty) classroomId = record.classroomId;
      }
    }
    return GuardPendingWrite(
      kind: kind,
      dateKey: _effectiveDateKey(),
      classroomId: classroomId,
      studentId: targetStudent,
      pickupId: pickupId,
    );
  }

  bool _matchesPendingPickup(GuardPickupRecord record, GuardPendingWrite pending) =>
      record.id.isNotEmpty &&
      record.studentId.isNotEmpty &&
      record.pickupDate == pending.dateKey &&
      (pending.pickupId.isEmpty || record.id == pending.pickupId) &&
      (pending.studentId.isEmpty || record.studentId == pending.studentId) &&
      (record.classroomId.isEmpty || pending.classroomId.isEmpty || record.classroomId == pending.classroomId);

  bool _pickupOutcomeVerified(GuardPickupRoster roster, List<GuardPickupRecord> pickups, GuardPendingWrite pending) {
    if (pickups.any(
      (record) =>
          record.pickupDate != pending.dateKey ||
          (record.classroomId.isNotEmpty && record.classroomId != pending.classroomId),
    )) {
      return false;
    }
    return roster.items.any((item) {
      final target =
          (pending.studentId.isNotEmpty && item.studentId == pending.studentId) ||
          (pending.pickupId.isNotEmpty &&
              (item.confirmedPickupId == pending.pickupId || item.scheduledPickup?.id == pending.pickupId));
      if (!target) return false;
      final matchingRecords = pickups.where((record) => record.id == pending.pickupId);
      if (pending.kind == GuardPendingWriteKind.undo) {
        return !item.departed && !matchingRecords.any((record) => record.isConfirmed);
      }
      return item.departed &&
          (item.confirmedPickupId?.isNotEmpty ?? false) &&
          (pending.pickupId.isEmpty || item.confirmedPickupId == pending.pickupId) &&
          !matchingRecords.any((record) => !record.isConfirmed);
    });
  }

  Future<void> _reconcilePendingWrite(Emitter<GuardGatePickupState> emit, Cancellation cancellation) async {
    final pending = state.pendingWrite;
    if (!state.unknownOutcome || pending == null || cancellation.isCancelled) return;
    // OTP request chưa có read receipt trong contract: roster không chứng minh kết quả gửi mã.
    if (pending.kind == GuardPendingWriteKind.otp) return;
    var verified = false;
    GuardPickupRoster? reconciledRoster;
    List<GuardPickupRecord>? reconciledPickups;
    List<GuardGateEvent>? reconciledArrivals;
    if (pending.kind == GuardPendingWriteKind.arrival) {
      final result = await _repo.getGateEvents(dateKey: pending.dateKey, cancellation: cancellation);
      verified =
          result.valueOrNull?.any(
            (entry) => entry.studentId == pending.studentId && entry.gateDate == pending.dateKey && entry.isArrival,
          ) ??
          false;
      reconciledArrivals = result.valueOrNull;
    } else if (pending.classroomId.isNotEmpty) {
      final (rosterResult, pickupsResult) = await (
        _repo.getPickupRoster(
          classroomId: pending.classroomId,
          pickupDate: pending.dateKey,
          cancellation: cancellation,
        ),
        _repo.getScheduledPickups(
          classroomId: pending.classroomId,
          pickupDate: pending.dateKey,
          cancellation: cancellation,
        ),
      ).wait;
      final roster = rosterResult.valueOrNull;
      if (roster != null &&
          pickupsResult.isSuccess &&
          _rosterScopeFailure(roster, pending.classroomId, pending.dateKey) == null) {
        verified = _pickupOutcomeVerified(roster, pickupsResult.valueOrNull!, pending);
        reconciledRoster = roster;
        reconciledPickups = pickupsResult.valueOrNull;
      }
    }
    if (emit.isDone || cancellation.isCancelled || !identical(state.pendingWrite, pending) || !verified) return;
    final sameDate = state.dateKey == pending.dateKey;
    final sameRoster = sameDate && state.selectedClassroomId == pending.classroomId;
    emit(
      state.copyWith(
        clearUnknownOutcome: true,
        clearSubmitFailure: true,
        submitStatus: SubmitStatus.idle,
        roster: sameRoster ? reconciledRoster : null,
        scheduledPickups: sameRoster ? reconciledPickups : null,
        clearRosterFailure: sameRoster && reconciledRoster != null,
        gateEvents: sameDate ? reconciledArrivals : null,
      ),
    );
  }
}
