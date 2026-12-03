import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/profile_change_request.dart';
import '../../domain/usecases/profile_request_usecases.dart';

part 'profile_requests_event.dart';
part 'profile_requests_state.dart';

/// BLoC tải danh sách yêu cầu cập nhật hồ sơ theo con đang chọn.
class ProfileRequestsBloc extends Bloc<ProfileRequestsEvent, ProfileRequestsState> {
  ProfileRequestsBloc(this._getRequests, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ProfileRequestsState()) {
    on<ProfileRequestsLoaded>(_onLoad, transformer: restartable());
    on<ProfileRequestsRefreshed>(_onRefresh, transformer: restartable());
  }

  final GetProfileChangeRequests _getRequests;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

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

    final sameStudent = state.studentId == studentId && state.requests.isNotEmpty;
    if (isRefresh && sameStudent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    } else {
      emit(ProfileRequestsState(status: LoadStatus.loading, studentId: studentId));
    }

    final result = await _getRequests(studentId: studentId, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && sameStudent) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(ProfileRequestsState(status: LoadStatus.failure, studentId: studentId, failure: failure));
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
            lastUpdated: _clock(),
          ),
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
