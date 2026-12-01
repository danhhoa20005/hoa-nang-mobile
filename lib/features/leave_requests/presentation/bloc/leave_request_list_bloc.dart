import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/usecases/leave_request_usecases.dart';

part 'leave_request_list_event.dart';
part 'leave_request_list_state.dart';

/// Quản lý danh sách đơn xin nghỉ cho cả phụ huynh (lọc theo bé) và giáo viên (lọc theo lớp).
class LeaveRequestListBloc extends Bloc<LeaveRequestListEvent, LeaveRequestListState> {
  LeaveRequestListBloc(this._getLeaveRequests, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const LeaveRequestListState()) {
    on<LeaveRequestLoadEvent>(_onLoad, transformer: restartable());
    on<LeaveRequestStatusFilterChanged>(_onFilterChanged);
  }

  final GetLeaveRequests _getLeaveRequests;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _onLoad(LeaveRequestLoadEvent event, Emitter<LeaveRequestListState> emit) async {
    final (studentId, classroomId, isRefresh) = switch (event) {
      LeaveRequestListStarted(:final studentId, :final classroomId) => (studentId, classroomId, false),
      LeaveRequestListRefreshed() => (state.studentId, state.classroomId, true),
    };
    if ((studentId == null || studentId.isEmpty) && (classroomId == null || classroomId.isEmpty)) return;

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final sameScope = studentId == state.studentId && classroomId == state.classroomId;
    final keepContent = isRefresh && sameScope && state.status.hasContent;
    final initialFilter = sameScope ? state.statusFilter : null;

    emit(
      keepContent
          ? state.copyWith(status: LoadStatus.refreshing, clearFailure: true)
          : LeaveRequestListState(
              status: LoadStatus.loading,
              studentId: studentId,
              classroomId: classroomId,
              statusFilter: initialFilter,
            ),
    );

    final result = await _getLeaveRequests(studentId: studentId, classroomId: classroomId, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    // NOTE: Đọc `state.statusFilter` SAU `await` để không ghi đè lựa chọn lọc mà người dùng vừa chạm trong lúc tải.
    final currentFilter = state.statusFilter;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        final fallbackStatus = keepContent
            ? (state.visibleItems.isEmpty ? LoadStatus.empty : LoadStatus.success)
            : LoadStatus.failure;
        emit(state.copyWith(status: fallbackStatus, failure: failure));
      },
      (items) {
        final visible = currentFilter == null
            ? items
            : items.where((item) => item.status == currentFilter).toList(growable: false);
        emit(
          LeaveRequestListState(
            status: visible.isEmpty ? LoadStatus.empty : LoadStatus.success,
            studentId: studentId,
            classroomId: classroomId,
            allItems: items,
            statusFilter: currentFilter,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  void _onFilterChanged(LeaveRequestStatusFilterChanged event, Emitter<LeaveRequestListState> emit) {
    final nextFilter = event.statusFilter;
    final nextVisible = nextFilter == null
        ? state.allItems
        : state.allItems.where((item) => item.status == nextFilter).toList(growable: false);
    final nextStatus = (state.status == LoadStatus.success || state.status == LoadStatus.empty)
        ? (nextVisible.isEmpty ? LoadStatus.empty : LoadStatus.success)
        : state.status;
    emit(state.copyWith(status: nextStatus, statusFilter: nextFilter, clearStatusFilter: nextFilter == null));
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
