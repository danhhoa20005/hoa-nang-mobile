import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/domain/usecases/attendance_usecases.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';

part 'student_detail_event.dart';
part 'student_detail_state.dart';

/// Hồ sơ chi tiết học sinh kèm lịch sử điểm danh 30 ngày gần nhất (giáo viên).
///
/// NOTE: Hồ sơ chính và lịch sử điểm danh được tách lỗi độc lập để lỗi điểm danh
/// không che mất cảnh báo dị ứng/bệnh nền và người được phép đón trẻ.
class StudentDetailBloc extends Bloc<StudentDetailEvent, StudentDetailState> {
  StudentDetailBloc({
    required GetStudentDetail getStudentDetail,
    required GetStudentAttendance getStudentAttendance,
    DateTime Function()? clock,
  }) : _getDetail = getStudentDetail,
       _getAttendance = getStudentAttendance,
       _clock = clock ?? DateTime.now,
       super(const StudentDetailState()) {
    on<StudentDetailLoadEvent>(_onLoad, transformer: restartable());
    on<StudentDetailAttendanceRetried>(_onRetryAttendance, transformer: restartable());
  }

  final GetStudentDetail _getDetail;
  final GetStudentAttendance _getAttendance;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  Cancellation? _attendanceCancellation;
  int _generation = 0;

  Future<void> _onLoad(StudentDetailLoadEvent event, Emitter<StudentDetailState> emit) async {
    final studentId = switch (event) {
      StudentDetailStarted(:final studentId) => studentId,
      StudentDetailRefreshed() => state.studentId,
    };
    if (studentId == null || studentId.isEmpty) {
      emit(const StudentDetailState(status: LoadStatus.failure, failure: NotFoundFailure()));
      return;
    }

    final isRefresh = event is StudentDetailRefreshed && state.status.hasContent;
    emit(
      isRefresh
          ? state.copyWith(status: LoadStatus.refreshing, clearFailure: true)
          : StudentDetailState(studentId: studentId, status: LoadStatus.loading, attendanceStatus: LoadStatus.loading),
    );

    _cancellation?.cancel();
    _attendanceCancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final (startKey, endKey) = _last30Days();
    final (detailResult, attendanceResult) = await (
      _getDetail(studentId, cancellation: cancellation),
      _getAttendance(studentId, startDateKey: startKey, endDateKey: endKey, cancellation: cancellation),
    ).wait;
    if (cancellation.isCancelled || generation != _generation || emit.isDone || state.studentId != studentId) return;

    detailResult.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.status.hasContent
              ? state.copyWith(status: LoadStatus.success, failure: failure)
              : state.copyWith(status: LoadStatus.failure, failure: failure),
        );
      },
      (detail) {
        final (attStatus, attRecords, attFailure) = attendanceResult.fold(
          (f) => f is CancelledFailure
              ? (state.attendanceStatus, state.attendanceRecords, state.attendanceFailure)
              : (LoadStatus.failure, state.attendanceRecords, f),
          (list) => (list.isEmpty ? LoadStatus.empty : LoadStatus.success, list, null),
        );
        emit(
          state.copyWith(
            status: LoadStatus.success,
            detail: detail,
            clearFailure: true,
            attendanceStatus: attStatus,
            attendanceRecords: attRecords,
            attendanceFailure: attFailure,
            clearAttendanceFailure: attFailure == null,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<void> _onRetryAttendance(StudentDetailAttendanceRetried event, Emitter<StudentDetailState> emit) async {
    final studentId = state.studentId;
    if (studentId == null || studentId.isEmpty) return;
    emit(state.copyWith(attendanceStatus: LoadStatus.loading, clearAttendanceFailure: true));
    _attendanceCancellation?.cancel();
    final cancellation = _attendanceCancellation = Cancellation();
    final generation = _generation;
    final (startKey, endKey) = _last30Days();
    final result = await _getAttendance(
      studentId,
      startDateKey: startKey,
      endDateKey: endKey,
      cancellation: cancellation,
    );
    if (cancellation.isCancelled || generation != _generation || emit.isDone || state.studentId != studentId) return;
    result.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(attendanceStatus: LoadStatus.failure, attendanceFailure: f));
      },
      (list) => emit(
        state.copyWith(
          attendanceStatus: list.isEmpty ? LoadStatus.empty : LoadStatus.success,
          attendanceRecords: list,
          clearAttendanceFailure: true,
        ),
      ),
    );
  }

  (String, String) _last30Days() {
    final now = SchoolTime.now(_clock());
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(now.year, now.month, now.day - 29);
    return (SchoolTime.dateKey(start), SchoolTime.dateKey(today));
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _attendanceCancellation?.cancel();
    return super.close();
  }
}
