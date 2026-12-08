import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../daily_care/domain/entities/care_entities.dart';
import '../../../daily_care/domain/usecases/daily_care_usecases.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';

part 'student_health_event.dart';
part 'student_health_state.dart';

/// BLoC tải chi tiết sức khỏe, ghi nhận sức khỏe hôm nay và hồ sơ cho con đang chọn (`P-08`).
///
/// NOTE: Dùng `restartable()` + [Cancellation] để khi phụ huynh chuyển con,
/// request của trẻ trước bị hủy ngay và không bao giờ ghi đè sang trẻ mới.
class StudentHealthBloc extends Bloc<StudentHealthEvent, StudentHealthState> {
  StudentHealthBloc(
    this._getStudentDetail, {
    GetStudentTransferHistory? getTransferHistory,
    GetStudentDailyReports? getDailyReports,
    bool Function(String module)? isModuleEnabled,
    DateTime Function()? clock,
  }) : _getTransferHistory = getTransferHistory,
       _getDailyReports = getDailyReports,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       _clock = clock ?? DateTime.now,
       super(const StudentHealthState()) {
    on<StudentHealthRequested>(_onLoad, transformer: restartable());
    on<StudentHealthRefreshed>(_onRefresh, transformer: restartable());
    on<StudentHealthCleared>(_onCleared);
  }

  static bool _allEnabled(String _) => true;

  final GetStudentDetail _getStudentDetail;
  final GetStudentTransferHistory? _getTransferHistory;
  final GetStudentDailyReports? _getDailyReports;
  final bool Function(String module) _isModuleEnabled;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  int _generation = 0;

  void _onCleared(StudentHealthCleared event, Emitter<StudentHealthState> emit) {
    _activeCancellation?.cancel();
    _generation++;
    emit(const StudentHealthState());
  }

  Future<void> _onLoad(StudentHealthRequested event, Emitter<StudentHealthState> emit) {
    return _fetch(event.studentId, isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(StudentHealthRefreshed event, Emitter<StudentHealthState> emit) {
    return _fetch(event.studentId, isRefresh: true, emit: emit);
  }

  Future<void> _fetch(String rawStudentId, {required bool isRefresh, required Emitter<StudentHealthState> emit}) async {
    _activeCancellation?.cancel();
    final studentId = rawStudentId.trim();
    if (studentId.isEmpty) {
      _generation++;
      emit(const StudentHealthState(status: LoadStatus.failure, failure: ValidationFailure()));
      return;
    }
    final cancellation = Cancellation();
    _activeCancellation = cancellation;
    final generation = ++_generation;

    final hasTransferUseCase = _getTransferHistory != null;
    final canLoadTodayHealth =
        _getDailyReports != null &&
        _isModuleEnabled(TenantModules.dailyCare) &&
        _isModuleEnabled(TenantModules.students);
    final sameStudent = state.studentId == studentId && state.detail != null;

    if (isRefresh && sameStudent) {
      emit(
        state.copyWith(
          status: LoadStatus.refreshing,
          transferHistoryStatus: hasTransferUseCase ? LoadStatus.refreshing : state.transferHistoryStatus,
          todayHealthStatus: canLoadTodayHealth ? LoadStatus.refreshing : LoadStatus.initial,
          clearTodayHealthReport: !canLoadTodayHealth,
          clearFailure: true,
          clearTransferHistoryFailure: true,
          clearTodayHealthFailure: true,
        ),
      );
    } else {
      // SECURITY: Xóa dữ liệu trẻ cũ trước khi tải trẻ mới để tránh lộ nhầm.
      emit(
        StudentHealthState(
          status: LoadStatus.loading,
          transferHistoryStatus: hasTransferUseCase ? LoadStatus.loading : LoadStatus.initial,
          todayHealthStatus: canLoadTodayHealth ? LoadStatus.loading : LoadStatus.initial,
          studentId: studentId,
        ),
      );
    }

    final detailFuture = _getStudentDetail(studentId, cancellation: cancellation);
    final transferFuture = _getTransferHistory?.call(studentId, cancellation: cancellation);
    final dailyFuture = canLoadTodayHealth ? _getDailyReports(studentId, cancellation: cancellation) : null;

    final result = await detailFuture;
    final transferResult = transferFuture == null ? null : await transferFuture;
    final dailyResult = dailyFuture == null ? null : await dailyFuture;

    if (emit.isDone ||
        isClosed ||
        cancellation.isCancelled ||
        generation != _generation ||
        state.studentId != studentId) {
      return;
    }

    var nextTransfers = sameStudent ? state.transferHistory : const <StudentTransferRecord>[];
    var nextTransferStatus = sameStudent ? state.transferHistoryStatus : LoadStatus.initial;
    Failure? nextTransferFailure;

    if (transferResult != null) {
      transferResult.fold(
        (failure) {
          if (failure is! CancelledFailure) {
            nextTransferStatus = LoadStatus.failure;
            nextTransferFailure = failure;
            if (!sameStudent) nextTransfers = const [];
          }
        },
        (records) {
          nextTransfers = List<StudentTransferRecord>.unmodifiable(records);
          nextTransferStatus = records.isEmpty ? LoadStatus.empty : LoadStatus.success;
          nextTransferFailure = null;
        },
      );
    }

    final todayKey = SchoolTime.todayKey(_clock());
    var nextTodayHealth = sameStudent && canLoadTodayHealth ? state.todayHealthReport : null;
    var nextTodayHealthStatus = canLoadTodayHealth
        ? (sameStudent ? state.todayHealthStatus : LoadStatus.initial)
        : LoadStatus.initial;
    Failure? nextTodayHealthFailure;

    if (dailyResult != null) {
      dailyResult.fold(
        (failure) {
          if (failure is! CancelledFailure) {
            nextTodayHealthStatus = LoadStatus.failure;
            nextTodayHealthFailure = failure;
            if (!sameStudent) nextTodayHealth = null;
          }
        },
        (reports) {
          final matched = _pickLatestTodayHealth(reports, todayKey);
          nextTodayHealth = matched;
          nextTodayHealthStatus = matched == null ? LoadStatus.empty : LoadStatus.success;
          nextTodayHealthFailure = null;
        },
      );
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && sameStudent && state.detail != null) {
          emit(
            state.copyWith(
              status: LoadStatus.success,
              failure: failure,
              transferHistory: nextTransfers,
              transferHistoryStatus: nextTransferStatus,
              transferHistoryFailure: nextTransferFailure,
              clearTransferHistoryFailure: nextTransferFailure == null,
              todayHealthReport: nextTodayHealth,
              clearTodayHealthReport: nextTodayHealth == null,
              todayHealthStatus: nextTodayHealthStatus,
              todayHealthFailure: nextTodayHealthFailure,
              clearTodayHealthFailure: nextTodayHealthFailure == null,
            ),
          );
        } else {
          emit(
            StudentHealthState(
              status: LoadStatus.failure,
              studentId: studentId,
              failure: failure,
              todayHealthReport: nextTodayHealth,
              todayHealthStatus: nextTodayHealthStatus,
              todayHealthFailure: nextTodayHealthFailure,
            ),
          );
        }
      },
      (detail) {
        final subSlicesHealthy =
            (!hasTransferUseCase || nextTransferFailure == null || nextTransferFailure is ForbiddenFailure) &&
            (!canLoadTodayHealth || nextTodayHealthFailure == null);
        emit(
          StudentHealthState(
            status: LoadStatus.success,
            studentId: studentId,
            detail: detail,
            transferHistory: nextTransfers,
            transferHistoryStatus: nextTransferStatus,
            transferHistoryFailure: nextTransferFailure,
            todayHealthReport: nextTodayHealth,
            todayHealthStatus: nextTodayHealthStatus,
            todayHealthFailure: nextTodayHealthFailure,
            lastUpdated: subSlicesHealthy ? _clock() : (sameStudent ? state.lastUpdated : null),
          ),
        );
      },
    );
  }

  static StudentDailyReport? _pickLatestTodayHealth(List<StudentDailyReport> reports, String todayKey) {
    StudentDailyReport? best;
    for (final r in reports) {
      if (r.dateKey != todayKey || r.content.health.trim().isEmpty) continue;
      final isNewer = best == null || (r.sentAt != null && (best.sentAt == null || !r.sentAt!.isBefore(best.sentAt!)));
      if (isNewer) best = r;
    }
    return best;
  }

  @override
  Future<void> close() {
    _generation++;
    _activeCancellation?.cancel();
    return super.close();
  }
}
