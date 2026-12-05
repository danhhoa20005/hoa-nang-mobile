import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/profile_change_request.dart';
import '../../domain/usecases/profile_request_usecases.dart';

part 'profile_requests_event.dart';
part 'profile_requests_state.dart';

/// BLoC tải danh sách yêu cầu cập nhật hồ sơ kèm hồ sơ hiện tại của con đang chọn.
class ProfileRequestsBloc extends Bloc<ProfileRequestsEvent, ProfileRequestsState> {
  ProfileRequestsBloc(this._getRequests, {GetStudentDetail? getStudentDetail, DateTime Function()? clock})
    : _getStudentDetail = getStudentDetail,
      _clock = clock ?? DateTime.now,
      super(const ProfileRequestsState()) {
    on<ProfileRequestsLoaded>(_onLoad, transformer: restartable());
    on<ProfileRequestsRefreshed>(_onRefresh, transformer: restartable());
    on<ProfileRequestsCleared>(_onCleared);
  }

  final GetProfileChangeRequests _getRequests;
  final GetStudentDetail? _getStudentDetail;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  int _generation = 0;

  void _onCleared(ProfileRequestsCleared event, Emitter<ProfileRequestsState> emit) {
    _activeCancellation?.cancel();
    _generation++;
    emit(const ProfileRequestsState());
  }

  Future<void> _onLoad(ProfileRequestsLoaded event, Emitter<ProfileRequestsState> emit) {
    return _fetch(event.studentId, isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(ProfileRequestsRefreshed event, Emitter<ProfileRequestsState> emit) {
    return _fetch(event.studentId, isRefresh: true, emit: emit);
  }

  Future<void> _fetch(String studentId, {required bool isRefresh, required Emitter<ProfileRequestsState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;
    final generation = ++_generation;

    final sameStudent = state.studentId == studentId && state.requests.isNotEmpty;
    if (isRefresh && sameStudent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    } else {
      emit(ProfileRequestsState(status: LoadStatus.loading, studentId: studentId));
    }

    final requestsFuture = _getRequests(studentId: studentId, cancellation: cancellation);
    final detailFuture = _getStudentDetail?.call(studentId, cancellation: cancellation);

    final result = await requestsFuture;
    final detailResult = detailFuture == null ? null : await detailFuture;
    if (emit.isDone ||
        isClosed ||
        cancellation.isCancelled ||
        generation != _generation ||
        state.studentId != studentId) {
      return;
    }

    var resolvedStudent = sameStudent ? state.currentStudent : null;
    if (detailResult != null) {
      detailResult.fold((_) {}, (detail) => resolvedStudent = detail);
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && sameStudent) {
          emit(state.copyWith(status: LoadStatus.success, currentStudent: resolvedStudent, failure: failure));
        } else {
          emit(
            ProfileRequestsState(
              status: LoadStatus.failure,
              studentId: studentId,
              currentStudent: resolvedStudent,
              failure: failure,
            ),
          );
        }
      },
      (items) {
        // NOTE: Lọc thêm phía client để phòng trường hợp backend trả nhiều học sinh.
        final filtered = items.where((r) => r.studentId.isEmpty || r.studentId == studentId).toList(growable: false);
        emit(
          ProfileRequestsState(
            status: filtered.isEmpty ? LoadStatus.empty : LoadStatus.success,
            studentId: studentId,
            requests: filtered,
            currentStudent: resolvedStudent,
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
