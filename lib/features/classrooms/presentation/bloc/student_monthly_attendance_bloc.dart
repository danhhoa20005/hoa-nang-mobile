import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/domain/usecases/attendance_usecases.dart';

part 'student_monthly_attendance_event.dart';
part 'student_monthly_attendance_state.dart';

/// Tải lịch sử điểm danh cá nhân theo từng tháng (hỗ trợ chuyển tháng trước/sau).
class StudentMonthlyAttendanceBloc extends Bloc<StudentMonthlyAttendanceEvent, StudentMonthlyAttendanceState> {
  StudentMonthlyAttendanceBloc({required GetStudentAttendance getStudentAttendance, DateTime Function()? clock})
    : _getAttendance = getStudentAttendance,
      _clock = clock ?? DateTime.now,
      super(StudentMonthlyAttendanceState(month: _normalizeMonth((clock ?? DateTime.now)()))) {
    on<StudentMonthlyAttendanceEvent>(_onEvent, transformer: restartable());
  }

  final GetStudentAttendance _getAttendance;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  int _generation = 0;

  static DateTime _normalizeMonth(DateTime raw) {
    final local = SchoolTime.now(raw);
    return DateTime(local.year, local.month);
  }

  Future<void> _onEvent(StudentMonthlyAttendanceEvent event, Emitter<StudentMonthlyAttendanceState> emit) async {
    final (studentId, targetMonth) = switch (event) {
      StudentMonthlyAttendanceStarted(:final studentId, :final initialMonth) => (
        studentId.trim(),
        initialMonth == null ? _normalizeMonth(_clock()) : DateTime(initialMonth.year, initialMonth.month),
      ),
      StudentMonthlyAttendanceMonthChanged(:final month) => (state.studentId, DateTime(month.year, month.month)),
      StudentMonthlyAttendanceRetried() => (state.studentId, state.month),
    };
    if (studentId.isEmpty) {
      emit(state.copyWith(status: LoadStatus.failure, failure: const NotFoundFailure()));
      return;
    }

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final gen = ++_generation;
    emit(StudentMonthlyAttendanceState(studentId: studentId, month: targetMonth, status: LoadStatus.loading));

    final start = DateTime(targetMonth.year, targetMonth.month, 1);
    final end = DateTime(targetMonth.year, targetMonth.month + 1, 0);
    final result = await _getAttendance(
      studentId,
      startDateKey: SchoolTime.dateKey(start),
      endDateKey: SchoolTime.dateKey(end),
      cancellation: cancellation,
    );
    if (cancellation.isCancelled || gen != _generation || emit.isDone || isClosed) return;
    if (state.studentId != studentId || state.month != targetMonth) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      },
      (list) => emit(
        state.copyWith(status: list.isEmpty ? LoadStatus.empty : LoadStatus.success, records: list, clearFailure: true),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
