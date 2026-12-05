import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

part 'parent_attendance_event.dart';
part 'parent_attendance_state.dart';

/// Lịch điểm danh theo tháng của con đang chọn (phụ huynh, chỉ đọc).
///
/// NOTE: Mọi event tải dùng chung một handler `restartable` ⇒ đổi con/đổi tháng
/// hủy request cũ (Cancellation) và bỏ response thuộc phạm vi cũ.
class ParentAttendanceBloc extends Bloc<ParentAttendanceEvent, ParentAttendanceState> {
  ParentAttendanceBloc(this._getStudentAttendance, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ParentAttendanceState()) {
    on<ParentAttendanceEvent>(_onLoad, transformer: restartable());
  }

  final GetStudentAttendance _getStudentAttendance;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _onLoad(ParentAttendanceEvent event, Emitter<ParentAttendanceState> emit) async {
    if (event is ParentAttendanceCleared) {
      _cancellation?.cancel();
      _generation++;
      emit(const ParentAttendanceState());
      return;
    }
    final now = SchoolTime.now(_clock());
    final (studentId, month) = switch (event) {
      ParentAttendanceStarted(:final studentId) => (studentId, state.month ?? DateTime(now.year, now.month)),
      ParentAttendanceMonthChanged(:final month) => (state.studentId, DateTime(month.year, month.month)),
      ParentAttendanceRefreshed() => (state.studentId, state.month ?? DateTime(now.year, now.month)),
      ParentAttendanceCleared() => (null, null),
    };
    if (studentId == null || month == null) return;
    final sameScope = studentId == state.studentId && month == state.month;
    emit(
      sameScope && state.status.hasContent
          ? state.copyWith(status: LoadStatus.refreshing)
          : ParentAttendanceState(studentId: studentId, month: month, status: LoadStatus.loading),
    );
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final result = await _getStudentAttendance(
      studentId,
      startDateKey: SchoolTime.dateKey(month),
      endDateKey: SchoolTime.dateKey(DateTime(month.year, month.month + 1, 0)),
      cancellation: cancellation,
    );
    if (cancellation.isCancelled ||
        generation != _generation ||
        emit.isDone ||
        isClosed ||
        state.studentId != studentId ||
        state.month != month) {
      return;
    }
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.status.hasContent
              ? state.copyWith(status: LoadStatus.success, failure: failure)
              : state.copyWith(status: LoadStatus.failure, failure: failure),
        );
      },
      (records) {
        emit(
          state.copyWith(
            status: records.isEmpty ? LoadStatus.empty : LoadStatus.success,
            records: records,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _cancellation?.cancel();
    return super.close();
  }
}
