import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/domain/usecases/attendance_usecases.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';

part 'student_detail_event.dart';
part 'student_detail_state.dart';

/// Hồ sơ chi tiết học sinh kèm chuyên cần 30 ngày, lịch sử chuyển lớp và thao tác cân đo/tiêm chủng.
class StudentDetailBloc extends Bloc<StudentDetailEvent, StudentDetailState> {
  StudentDetailBloc({
    required GetStudentDetail getStudentDetail,
    required GetStudentAttendance getStudentAttendance,
    GetStudentTransferHistory? getTransferHistory,
    UpsertStudentGrowthRecord? upsertGrowthRecord,
    DeleteStudentGrowthRecord? deleteGrowthRecord,
    AddStudentVaccination? addVaccination,
    DeleteStudentVaccination? deleteVaccination,
    DateTime Function()? clock,
  }) : _getDetail = getStudentDetail,
       _getAttendance = getStudentAttendance,
       _getTransferHistory = getTransferHistory,
       _upsertGrowth = upsertGrowthRecord,
       _deleteGrowth = deleteGrowthRecord,
       _addVaccination = addVaccination,
       _deleteVaccination = deleteVaccination,
       _clock = clock ?? DateTime.now,
       super(const StudentDetailState()) {
    on<StudentDetailLoadEvent>(_onLoad, transformer: restartable());
    on<StudentDetailAttendanceRetried>(_onRetryAttendance, transformer: restartable());
    on<StudentDetailTransferHistoryRetried>(_onRetryTransferHistory, transformer: restartable());
    on<StudentDetailUpdated>(_onDetailUpdated);
    on<StudentDetailMutationCleared>(_onMutationCleared);
    on<StudentHealthMutationEvent>(_onHealthMutation, transformer: droppable());
  }

  final GetStudentDetail _getDetail;
  final GetStudentAttendance _getAttendance;
  final GetStudentTransferHistory? _getTransferHistory;
  final UpsertStudentGrowthRecord? _upsertGrowth;
  final DeleteStudentGrowthRecord? _deleteGrowth;
  final AddStudentVaccination? _addVaccination;
  final DeleteStudentVaccination? _deleteVaccination;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  Cancellation? _attendanceCancellation;
  Cancellation? _transferCancellation;
  bool _attendanceEnabled = true;
  bool _nutritionEnabled = true;
  int _generation = 0;
  int _scopeGeneration = 0;

  Future<void> _onLoad(StudentDetailLoadEvent event, Emitter<StudentDetailState> emit) async {
    switch (event) {
      case StudentDetailStarted(:final attendanceEnabled, :final nutritionEnabled):
        _attendanceEnabled = attendanceEnabled;
        _nutritionEnabled = nutritionEnabled;
      case StudentDetailRefreshed(:final attendanceEnabled, :final nutritionEnabled):
        if (attendanceEnabled != null) _attendanceEnabled = attendanceEnabled;
        if (nutritionEnabled != null) _nutritionEnabled = nutritionEnabled;
    }

    final rawStudentId = switch (event) {
      StudentDetailStarted(:final studentId) => studentId,
      StudentDetailRefreshed() => state.studentId,
    };
    final studentId = rawStudentId?.trim();
    if (studentId == null || studentId.isEmpty) {
      _scopeGeneration++;
      emit(const StudentDetailState(status: LoadStatus.failure, failure: NotFoundFailure()));
      return;
    }
    final sameStudent = state.studentId == studentId;
    if (!sameStudent) {
      _scopeGeneration++;
    }

    final getTransfer = _getTransferHistory;
    final isRefresh = event is StudentDetailRefreshed && state.status.hasContent;
    emit(
      isRefresh
          ? state.copyWith(
              status: LoadStatus.refreshing,
              attendanceEnabled: _attendanceEnabled,
              nutritionEnabled: _nutritionEnabled,
              clearFailure: true,
            )
          : StudentDetailState(
              studentId: studentId,
              status: LoadStatus.loading,
              attendanceStatus: _attendanceEnabled ? LoadStatus.loading : LoadStatus.empty,
              transferStatus: getTransfer == null ? LoadStatus.initial : LoadStatus.loading,
              mutationStatus: sameStudent ? state.mutationStatus : SubmitStatus.idle,
              mutationFailure: sameStudent ? state.mutationFailure : null,
              mutationForbidden: sameStudent && state.mutationForbidden,
              hasUnknownMutation: sameStudent && state.hasUnknownMutation,
              attendanceEnabled: _attendanceEnabled,
              nutritionEnabled: _nutritionEnabled,
            ),
    );

    _cancellation?.cancel();
    _attendanceCancellation?.cancel();
    _transferCancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final (startKey, endKey) = _last30Days();
    final (detailResult, attendanceResult, transferResult) = await (
      _getDetail(studentId, cancellation: cancellation),
      _attendanceEnabled
          ? _getAttendance(studentId, startDateKey: startKey, endDateKey: endKey, cancellation: cancellation)
          : Future<Result<List<AttendanceRecord>>?>.value(null),
      getTransfer == null
          ? Future<Result<List<StudentTransferRecord>>?>.value(null)
          : getTransfer(studentId, cancellation: cancellation),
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
        if (detail.summary.id != studentId) {
          const mismatch = MalformedResponseFailure(message: 'Student detail studentId mismatch');
          emit(
            state.status.hasContent
                ? state.copyWith(status: LoadStatus.success, failure: mismatch)
                : state.copyWith(status: LoadStatus.failure, failure: mismatch),
          );
          return;
        }
        final (attStatus, attRecords, attFailure) = !_attendanceEnabled
            ? (LoadStatus.empty, const <AttendanceRecord>[], null)
            : _resolveAttendance(attendanceResult);
        final (trStatus, trRecords, trFailure) = _resolveTransfer(transferResult);
        final clearUnknownMutation = state.hasUnknownMutation;
        emit(
          state.copyWith(
            status: LoadStatus.success,
            detail: detail,
            clearFailure: true,
            attendanceStatus: attStatus,
            attendanceRecords: attRecords,
            attendanceFailure: attFailure,
            clearAttendanceFailure: attFailure == null,
            transferStatus: trStatus,
            transferHistory: trRecords,
            transferFailure: trFailure,
            clearTransferFailure: trFailure == null,
            mutationStatus: clearUnknownMutation ? SubmitStatus.idle : state.mutationStatus,
            clearMutationFailure: clearUnknownMutation,
            hasUnknownMutation: false,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  (LoadStatus, List<AttendanceRecord>, Failure?) _resolveAttendance(Result<List<AttendanceRecord>>? result) {
    if (result == null) return (LoadStatus.empty, const <AttendanceRecord>[], null);
    return result.fold((f) {
      if (f is CancelledFailure) {
        return (state.attendanceStatus, state.attendanceRecords, state.attendanceFailure);
      }
      if (f is ForbiddenFailure && f.isModuleDisabled) {
        return (LoadStatus.empty, const <AttendanceRecord>[], null);
      }
      return (LoadStatus.failure, state.attendanceRecords, f);
    }, (list) => (list.isEmpty ? LoadStatus.empty : LoadStatus.success, list, null));
  }

  (LoadStatus, List<StudentTransferRecord>, Failure?) _resolveTransfer(Result<List<StudentTransferRecord>>? result) {
    if (result == null) return (state.transferStatus, state.transferHistory, state.transferFailure);
    return result.fold((f) {
      if (f is CancelledFailure) {
        return (state.transferStatus, state.transferHistory, state.transferFailure);
      }
      if (f is ForbiddenFailure && f.isModuleDisabled) {
        return (LoadStatus.empty, const <StudentTransferRecord>[], null);
      }
      return (LoadStatus.failure, state.transferHistory, f);
    }, (list) => (list.isEmpty ? LoadStatus.empty : LoadStatus.success, list, null));
  }

  Future<void> _onRetryAttendance(StudentDetailAttendanceRetried event, Emitter<StudentDetailState> emit) async {
    final studentId = state.studentId;
    if (studentId == null || studentId.isEmpty) return;
    if (!_attendanceEnabled) {
      emit(
        state.copyWith(attendanceStatus: LoadStatus.empty, attendanceRecords: const [], clearAttendanceFailure: true),
      );
      return;
    }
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
        if (f is ForbiddenFailure && f.isModuleDisabled) {
          emit(
            state.copyWith(
              attendanceStatus: LoadStatus.empty,
              attendanceRecords: const [],
              clearAttendanceFailure: true,
            ),
          );
          return;
        }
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

  Future<void> _onRetryTransferHistory(
    StudentDetailTransferHistoryRetried event,
    Emitter<StudentDetailState> emit,
  ) async {
    final studentId = state.studentId;
    final getTransfer = _getTransferHistory;
    if (studentId == null || studentId.isEmpty || getTransfer == null) return;
    emit(state.copyWith(transferStatus: LoadStatus.loading, clearTransferFailure: true));
    _transferCancellation?.cancel();
    final cancellation = _transferCancellation = Cancellation();
    final generation = _generation;
    final result = await getTransfer(studentId, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone || state.studentId != studentId) return;
    result.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(transferStatus: LoadStatus.failure, transferFailure: f));
      },
      (list) => emit(
        state.copyWith(
          transferStatus: list.isEmpty ? LoadStatus.empty : LoadStatus.success,
          transferHistory: list,
          clearTransferFailure: true,
        ),
      ),
    );
  }

  void _onDetailUpdated(StudentDetailUpdated event, Emitter<StudentDetailState> emit) {
    final incoming = event.detail;
    if (incoming != null) {
      final activeId = state.studentId;
      if (activeId == null || activeId.isEmpty || incoming.summary.id != activeId) {
        emit(
          state.copyWith(
            mutationStatus: SubmitStatus.failure,
            mutationFailure: const MalformedResponseFailure(message: 'Mismatched studentId on detail update'),
            hasUnknownMutation: true,
          ),
        );
        return;
      }
    }
    emit(
      state.copyWith(
        detail: incoming ?? state.detail,
        mutationForbidden: event.forbidden ? true : state.mutationForbidden,
        lastUpdated: incoming == null ? state.lastUpdated : _clock(),
      ),
    );
  }

  void _onMutationCleared(StudentDetailMutationCleared event, Emitter<StudentDetailState> emit) {
    if (state.hasUnknownMutation || state.mutationStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(mutationStatus: SubmitStatus.idle, clearMutationFailure: true));
  }

  Future<void> _onHealthMutation(StudentHealthMutationEvent event, Emitter<StudentDetailState> emit) async {
    final studentId = state.studentId;
    if (studentId == null ||
        studentId.isEmpty ||
        state.hasUnknownMutation ||
        state.mutationStatus == SubmitStatus.submitting) {
      return;
    }
    final scopeGen = _scopeGeneration;
    emit(state.copyWith(mutationStatus: SubmitStatus.submitting, clearMutationFailure: true));
    final result = await _dispatchHealthMutation(studentId, event);
    if (result == null || scopeGen != _scopeGeneration || emit.isDone || state.studentId != studentId) return;
    result.fold(
      (failure) {
        final isIndeterminate =
            failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;
        emit(
          state.copyWith(
            mutationStatus: SubmitStatus.failure,
            mutationFailure: failure,
            mutationForbidden: failure is ForbiddenFailure ? true : state.mutationForbidden,
            hasUnknownMutation: state.hasUnknownMutation || isIndeterminate,
          ),
        );
      },
      (updated) {
        if (updated.summary.id != studentId) {
          emit(
            state.copyWith(
              mutationStatus: SubmitStatus.failure,
              mutationFailure: const MalformedResponseFailure(message: 'Post-mutation studentId mismatch'),
              hasUnknownMutation: true,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            detail: updated,
            mutationStatus: SubmitStatus.success,
            clearMutationFailure: true,
            hasUnknownMutation: false,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<Result<StudentDetail>?> _dispatchHealthMutation(String studentId, StudentHealthMutationEvent event) async {
    return switch (event) {
      StudentGrowthUpsertSubmitted(:final input) => _upsertGrowth?.call(studentId, input),
      StudentGrowthDeleteRequested(:final recordId) => _deleteGrowth?.call(studentId, recordId),
      StudentVaccinationAddSubmitted(:final input) => _addVaccination?.call(studentId, input),
      StudentVaccinationDeleteRequested(:final vaxId) => _deleteVaccination?.call(studentId, vaxId),
    };
  }

  (String, String) _last30Days() {
    final now = SchoolTime.now(_clock());
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(now.year, now.month, now.day - 29);
    return (SchoolTime.dateKey(start), SchoolTime.dateKey(today));
  }

  @override
  Future<void> close() {
    _scopeGeneration++;
    _generation++;
    _cancellation?.cancel();
    _attendanceCancellation?.cancel();
    _transferCancellation?.cancel();
    return super.close();
  }
}
