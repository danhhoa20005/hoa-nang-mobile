import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';

part 'student_health_event.dart';
part 'student_health_state.dart';

/// BLoC tải chi tiết sức khỏe và hồ sơ cho con đang chọn.
///
/// NOTE: Dùng `restartable()` + [Cancellation] để khi phụ huynh chuyển con,
/// request của trẻ trước bị hủy ngay và không bao giờ ghi đè sang trẻ mới.
class StudentHealthBloc extends Bloc<StudentHealthEvent, StudentHealthState> {
  StudentHealthBloc(this._getStudentDetail, {GetStudentTransferHistory? getTransferHistory, DateTime Function()? clock})
    : _getTransferHistory = getTransferHistory,
      _clock = clock ?? DateTime.now,
      super(const StudentHealthState()) {
    on<StudentHealthRequested>(_onLoad, transformer: restartable());
    on<StudentHealthRefreshed>(_onRefresh, transformer: restartable());
    on<StudentHealthCleared>(_onCleared);
  }

  final GetStudentDetail _getStudentDetail;
  final GetStudentTransferHistory? _getTransferHistory;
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

  Future<void> _fetch(String studentId, {required bool isRefresh, required Emitter<StudentHealthState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;
    final generation = ++_generation;

    final hasTransferUseCase = _getTransferHistory != null;
    final sameStudent = state.studentId == studentId && state.detail != null;
    if (isRefresh && sameStudent) {
      emit(
        state.copyWith(
          status: LoadStatus.refreshing,
          transferHistoryStatus: hasTransferUseCase ? LoadStatus.refreshing : state.transferHistoryStatus,
          clearFailure: true,
          clearTransferHistoryFailure: true,
        ),
      );
    } else {
      // SECURITY: Xóa dữ liệu trẻ cũ trước khi tải trẻ mới để tránh lộ nhầm.
      emit(
        StudentHealthState(
          status: LoadStatus.loading,
          transferHistoryStatus: hasTransferUseCase ? LoadStatus.loading : LoadStatus.initial,
          studentId: studentId,
        ),
      );
    }

    final detailFuture = _getStudentDetail(studentId, cancellation: cancellation);
    final transferFuture = _getTransferHistory?.call(studentId, cancellation: cancellation);

    final result = await detailFuture;
    final transferResult = transferFuture == null ? null : await transferFuture;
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
            ),
          );
        } else {
          emit(StudentHealthState(status: LoadStatus.failure, studentId: studentId, failure: failure));
        }
      },
      (detail) {
        emit(
          StudentHealthState(
            status: LoadStatus.success,
            studentId: studentId,
            detail: detail,
            transferHistory: nextTransfers,
            transferHistoryStatus: nextTransferStatus,
            transferHistoryFailure: nextTransferFailure,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _activeCancellation?.cancel();
    return super.close();
  }
}
