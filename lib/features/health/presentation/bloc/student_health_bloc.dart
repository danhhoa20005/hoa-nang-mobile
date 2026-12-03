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
  StudentHealthBloc(this._getStudentDetail, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const StudentHealthState()) {
    on<StudentHealthRequested>(_onLoad, transformer: restartable());
    on<StudentHealthRefreshed>(_onRefresh, transformer: restartable());
  }

  final GetStudentDetail _getStudentDetail;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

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

    final sameStudent = state.studentId == studentId && state.detail != null;
    if (isRefresh && sameStudent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    } else {
      // SECURITY: Xóa dữ liệu trẻ cũ trước khi tải trẻ mới để tránh lộ nhầm.
      emit(StudentHealthState(status: LoadStatus.loading, studentId: studentId));
    }

    final result = await _getStudentDetail(studentId, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && sameStudent && state.detail != null) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(StudentHealthState(status: LoadStatus.failure, studentId: studentId, failure: failure));
        }
      },
      (detail) {
        emit(
          StudentHealthState(status: LoadStatus.success, studentId: studentId, detail: detail, lastUpdated: _clock()),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
