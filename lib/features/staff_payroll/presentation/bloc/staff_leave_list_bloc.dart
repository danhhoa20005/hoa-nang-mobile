import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../../domain/usecases/staff_payroll_usecases.dart';

part 'staff_leave_list_event.dart';
part 'staff_leave_list_state.dart';

/// BLoC lịch sử đơn nghỉ phép nhân sự (`GET /hr/my-leave-requests`).
class StaffLeaveListBloc extends Bloc<StaffLeaveListEvent, StaffLeaveListState> {
  StaffLeaveListBloc(this._getMyLeaveRequests, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const StaffLeaveListState()) {
    on<StaffLeaveListLoaded>(_onLoad, transformer: restartable());
    on<StaffLeaveListRefreshed>(_onRefresh, transformer: restartable());
  }

  final GetMyStaffLeaveRequests _getMyLeaveRequests;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

  Future<void> _onLoad(StaffLeaveListLoaded event, Emitter<StaffLeaveListState> emit) {
    return _fetch(isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(StaffLeaveListRefreshed event, Emitter<StaffLeaveListState> emit) {
    return _fetch(isRefresh: true, emit: emit);
  }

  Future<void> _fetch({required bool isRefresh, required Emitter<StaffLeaveListState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final hasContent = state.requests.isNotEmpty;
    emit(
      state.copyWith(status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true),
    );

    final result = await _getMyLeaveRequests(cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
      },
      (data) {
        emit(
          StaffLeaveListState(
            status: data.requests.isEmpty ? LoadStatus.empty : LoadStatus.success,
            employee: data.employee,
            requests: data.requests,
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
