part of 'nutrition_bloc.dart';

/// Phần xử lý giao/nhận suất ăn và chọn thực đơn của [NutritionBloc].
extension _NutritionServingHandlers on NutritionBloc {
  Future<void> _onMealServingRefreshed(NutritionMealServingRefreshed event, Emitter<NutritionState> emit) async {
    final classroomId = state.classroomId;
    if (!state.isTeacher || classroomId == null || classroomId.isEmpty || _getMealServings == null) return;

    _servingCancellation?.cancel();
    final cancellation = _servingCancellation = Cancellation();
    final generation = _generation;
    final todayKey = SchoolTime.todayKey(_clock());

    emit(
      state.copyWith(
        servingStatus: state.mealServing != null ? LoadStatus.refreshing : LoadStatus.loading,
        servingDateKey: todayKey,
        clearServingFailure: true,
      ),
    );

    final result = await _getMealServings(dateKey: todayKey, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || generation != _generation || state.classroomId != classroomId) {
      return;
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(
            servingStatus: state.mealServing != null ? LoadStatus.success : LoadStatus.failure,
            servingFailure: failure,
          ),
        );
      },
      (records) {
        final serving = records.where((r) => r.classroomId == classroomId).firstOrNull;
        emit(
          state.copyWith(
            servingStatus: serving == null ? LoadStatus.empty : LoadStatus.success,
            mealServing: serving,
            clearMealServing: serving == null,
            clearServingFailure: true,
            servingDateKey: todayKey,
          ),
        );
      },
    );
  }

  Future<void> _onMealReceiptSubmitted(NutritionMealReceiptSubmitted event, Emitter<NutritionState> emit) async {
    final classroomId = state.classroomId;
    final serving = state.mealServing;
    if (!state.isTeacher || classroomId == null || classroomId.isEmpty || serving == null) return;
    if (_confirmMealReceived == null) return;

    final todayKey = SchoolTime.todayKey(_clock());
    final delivered = serving.deliveredCount;
    final trimmedNote = event.note.trim();

    if (serving.dateKey != todayKey ||
        !serving.canConfirmReceived ||
        delivered == null ||
        event.count < 0 ||
        event.count > delivered ||
        (event.count != delivered && trimmedNote.isEmpty) ||
        trimmedNote.length > MealServingRecord.noteMaxLength) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const ValidationFailure()));
      return;
    }

    final generation = _generation;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));

    // SECURITY/UX: Không optimistic update — chỉ cập nhật khi server trả 200 rồi tải lại từ server.
    final result = await _confirmMealReceived(
      classroomId: classroomId,
      dateKey: todayKey,
      count: event.count,
      note: trimmedNote,
    );
    if (emit.isDone || isClosed || generation != _generation || state.classroomId != classroomId) return;

    MealServingRecord? confirmed;
    result.fold(
      (failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure)),
      (record) => confirmed = record,
    );
    if (confirmed == null) return;

    emit(
      state.copyWith(
        mealServing: confirmed,
        servingStatus: LoadStatus.success,
        clearServingFailure: true,
        submitStatus: SubmitStatus.success,
        clearSubmitFailure: true,
      ),
    );

    if (!isClosed && _getMealServings != null) {
      _servingCancellation?.cancel();
      final reloadCancellation = _servingCancellation = Cancellation();
      final reload = await _getMealServings(dateKey: todayKey, cancellation: reloadCancellation);
      if (emit.isDone ||
          isClosed ||
          reloadCancellation.isCancelled ||
          generation != _generation ||
          state.classroomId != classroomId) {
        return;
      }
      reload.fold((_) {}, (records) {
        final fresh = records.where((r) => r.classroomId == classroomId).firstOrNull;
        if (fresh != null) {
          emit(
            state.copyWith(
              mealServing: fresh,
              servingStatus: LoadStatus.success,
              clearServingFailure: true,
              servingDateKey: todayKey,
            ),
          );
        }
      });
    }
  }

  List<WeeklyMenu> _filterMenus(List<WeeklyMenu> allMenus, {required String? classroomId, required bool isTeacher}) {
    if (classroomId == null || classroomId.isEmpty) return allMenus;
    final matched = allMenus.where((m) => m.classroomId == classroomId).toList(growable: false);
    if (isTeacher) return matched;
    // NOTE: Theo hợp đồng, phụ huynh fallback sang tất cả thực đơn công bố nếu không khớp lớp.
    return matched.isNotEmpty ? matched : allMenus;
  }

  String _pickInitialMenuId(List<WeeklyMenu> menus, {String? previousId}) {
    if (previousId != null && menus.any((m) => m.id == previousId)) return previousId;
    final today = SchoolTime.now(_clock());
    final todayDay = DateTime(today.year, today.month, today.day);
    for (final menu in menus) {
      if (menu.startDate != null && menu.endDate != null) {
        final s = SchoolTime.toSchool(menu.startDate!);
        final e = SchoolTime.toSchool(menu.endDate!);
        final startDay = DateTime(s.year, s.month, s.day);
        final endDay = DateTime(e.year, e.month, e.day);
        if (!todayDay.isBefore(startDay) && !todayDay.isAfter(endDay)) return menu.id;
      }
    }
    return menus.first.id;
  }
}
