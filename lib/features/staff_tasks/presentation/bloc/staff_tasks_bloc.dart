import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/principal_task.dart';
import '../../domain/repositories/staff_tasks_repository.dart';

part 'staff_tasks_event.dart';
part 'staff_tasks_state.dart';

/// BLoC quản lý danh sách & cập nhật nhiệm vụ Ban Giám hiệu giao cho các bộ phận.
class StaffTasksBloc extends Bloc<StaffTasksEvent, StaffTasksState> {
  StaffTasksBloc(this._repo) : super(const StaffTasksState()) {
    on<StaffTasksLoaded>(_onLoaded, transformer: restartable());
    on<StaffTasksRefreshed>(_onRefreshed, transformer: droppable());
    on<StaffTasksDepartmentStaffLoaded>(_onStaffLoaded, transformer: restartable());
    on<StaffTaskCreated>(_onCreated, transformer: droppable());
    on<StaffTaskStatusUpdated>(_onStatusUpdated, transformer: droppable());
  }

  final StaffTasksRepository _repo;

  Future<void> _onLoaded(StaffTasksLoaded event, Emitter<StaffTasksState> emit) async {
    final cancellation = Cancellation();
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        statusFilter: event.statusFilter,
        clearStatusFilter: event.statusFilter == null,
        departmentFilter: event.departmentFilter,
        clearDepartmentFilter: event.departmentFilter == null,
        clearFailure: true,
      ),
    );
    await _fetch(emit, statusFilter: event.statusFilter, departmentFilter: event.departmentFilter, c: cancellation);
  }

  Future<void> _onRefreshed(StaffTasksRefreshed event, Emitter<StaffTasksState> emit) async {
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _fetch(emit, statusFilter: state.statusFilter, departmentFilter: state.departmentFilter);
  }

  Future<void> _fetch(
    Emitter<StaffTasksState> emit, {
    PrincipalTaskStatus? statusFilter,
    String? departmentFilter,
    Cancellation? c,
  }) async {
    final res = await _repo.listTasks(status: statusFilter, department: departmentFilter, cancellation: c);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(status: state.tasks.isEmpty ? LoadStatus.failure : LoadStatus.success, failure: f));
      },
      (items) {
        emit(
          state.copyWith(
            status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            tasks: items,
            lastUpdated: DateTime.now(),
            clearFailure: true,
          ),
        );
      },
    );
  }

  Future<void> _onStaffLoaded(StaffTasksDepartmentStaffLoaded event, Emitter<StaffTasksState> emit) async {
    final res = await _repo.listDepartmentStaff(department: event.department);
    if (emit.isDone) return;
    res.fold((_) {}, (staff) => emit(state.copyWith(staffOptions: staff)));
  }

  Future<void> _onCreated(StaffTaskCreated event, Emitter<StaffTasksState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.createTask(
      title: event.title,
      department: event.department,
      description: event.description,
      assignedTo: event.assignedTo,
      dueDate: event.dueDate,
      priority: event.priority,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: 'Đã giao nhiệm vụ mới cho bộ phận.'));
      await _fetch(emit, statusFilter: state.statusFilter, departmentFilter: state.departmentFilter);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onStatusUpdated(StaffTaskStatusUpdated event, Emitter<StaffTasksState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.updateTaskStatus(
      taskId: event.taskId,
      status: event.status,
      note: event.note,
      resultNote: event.resultNote,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: 'Đã cập nhật tiến độ nhiệm vụ.'));
      await _fetch(emit, statusFilter: state.statusFilter, departmentFilter: state.departmentFilter);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
