import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcements_repository.dart';
import '../../domain/usecases/announcements_usecases.dart';

part 'announcements_event.dart';
part 'announcements_state.dart';

/// Danh sách thông báo lớp (phụ huynh lọc theo lớp bé / tất cả + đối chiếu Sổ bé;
/// giáo viên & hiệu trưởng lọc theo lớp đang chọn).
class AnnouncementsBloc extends Bloc<AnnouncementsEvent, AnnouncementsState> {
  AnnouncementsBloc(
    this._getAnnouncements, {
    AnnouncementsRepository? repository,
    bool Function(String module)? isModuleEnabled,
  }) : _repository = repository,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       super(const AnnouncementsState()) {
    on<AnnouncementsStarted>(_onStarted, transformer: restartable());
    on<AnnouncementsClassroomChanged>(_onClassroomChanged, transformer: restartable());
    on<AnnouncementsParentChildChanged>(_onParentChildChanged, transformer: restartable());
    on<AnnouncementsParentFilterModeChanged>(_onParentFilterModeChanged, transformer: restartable());
    on<AnnouncementsRefreshed>(_onRefreshed, transformer: restartable());
    on<AnnouncementsLoadMoreRequested>(_onLoadMoreRequested);
  }

  static bool _allEnabled(String _) => true;

  final GetAnnouncements _getAnnouncements;
  final AnnouncementsRepository? _repository;
  final bool Function(String module) _isModuleEnabled;
  Cancellation? _cancellation;

  Future<void> _onStarted(AnnouncementsStarted event, Emitter<AnnouncementsState> emit) {
    final childCls = event.childClassroomId;
    emit(
      state.copyWith(
        childClassroomId: childCls,
        clearChildClassroomId: childCls == null,
        filterByChildClass: true,
        visibleCount: AnnouncementsState.defaultPageSize,
      ),
    );
    return _fetch(
      classroomId: event.classroomId,
      careClassroomId: childCls,
      emit: emit,
      keepCurrentOnError: false,
      resetVisibleCount: true,
    );
  }

  Future<void> _onClassroomChanged(AnnouncementsClassroomChanged event, Emitter<AnnouncementsState> emit) async {
    if (event.classroomId == state.classroomId && state.status != LoadStatus.initial) return;
    emit(
      state.copyWith(
        classroomId: event.classroomId,
        clearClassroomId: event.classroomId == null,
        items: const [],
        visibleCount: AnnouncementsState.defaultPageSize,
        clearFailure: true,
      ),
    );
    await _fetch(
      classroomId: event.classroomId,
      careClassroomId: state.childClassroomId,
      emit: emit,
      keepCurrentOnError: false,
      resetVisibleCount: true,
    );
  }

  Future<void> _onParentChildChanged(AnnouncementsParentChildChanged event, Emitter<AnnouncementsState> emit) async {
    final nextChildCls = event.childClassroomId;
    if (nextChildCls == state.childClassroomId && state.status != LoadStatus.initial) return;
    final nextQueryCls = state.filterByChildClass ? nextChildCls : null;
    emit(
      state.copyWith(
        classroomId: nextQueryCls,
        clearClassroomId: nextQueryCls == null,
        childClassroomId: nextChildCls,
        clearChildClassroomId: nextChildCls == null,
        items: const [],
        careReportDateKeys: const <String>{},
        visibleCount: AnnouncementsState.defaultPageSize,
        clearFailure: true,
      ),
    );
    await _fetch(
      classroomId: nextQueryCls,
      careClassroomId: nextChildCls,
      emit: emit,
      keepCurrentOnError: false,
      resetVisibleCount: true,
    );
  }

  Future<void> _onParentFilterModeChanged(
    AnnouncementsParentFilterModeChanged event,
    Emitter<AnnouncementsState> emit,
  ) async {
    if (event.filterByChildClass == state.filterByChildClass && state.status != LoadStatus.initial) return;
    final nextQueryCls = event.filterByChildClass ? state.childClassroomId : null;
    emit(
      state.copyWith(
        filterByChildClass: event.filterByChildClass,
        classroomId: nextQueryCls,
        clearClassroomId: nextQueryCls == null,
        items: const [],
        visibleCount: AnnouncementsState.defaultPageSize,
        clearFailure: true,
      ),
    );
    await _fetch(
      classroomId: nextQueryCls,
      careClassroomId: state.childClassroomId,
      emit: emit,
      keepCurrentOnError: false,
      resetVisibleCount: true,
    );
  }

  Future<void> _onRefreshed(AnnouncementsRefreshed event, Emitter<AnnouncementsState> emit) => _fetch(
    classroomId: state.classroomId,
    careClassroomId: state.childClassroomId,
    emit: emit,
    keepCurrentOnError: state.items.isNotEmpty,
    resetVisibleCount: false,
  );

  void _onLoadMoreRequested(AnnouncementsLoadMoreRequested event, Emitter<AnnouncementsState> emit) {
    if (!state.hasMoreVisible) return;
    emit(state.copyWith(visibleCount: state.visibleCount + AnnouncementsState.defaultPageSize));
  }

  Future<void> _fetch({
    required String? classroomId,
    required String? careClassroomId,
    required Emitter<AnnouncementsState> emit,
    required bool keepCurrentOnError,
    required bool resetVisibleCount,
  }) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    emit(
      state.copyWith(
        status: keepCurrentOnError ? LoadStatus.refreshing : LoadStatus.loading,
        classroomId: classroomId,
        clearClassroomId: classroomId == null,
        visibleCount: resetVisibleCount ? AnnouncementsState.defaultPageSize : state.visibleCount,
        clearFailure: true,
      ),
    );
    final expectedScope = state.scope;

    final listFuture = _getAnnouncements(classroomId: classroomId, cancellation: cancellation);
    final careFuture = _loadCareDateKeys(classroomId: careClassroomId, cancellation: cancellation);

    final result = await listFuture;
    final careKeys = await careFuture;
    // SECURITY/RACE: Chặn response của lớp cũ ghi đè lớp vừa chuyển.
    if (emit.isDone || cancellation.isCancelled || state.scope != expectedScope) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: keepCurrentOnError ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (items) => emit(
        state.copyWith(
          status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          items: items,
          careReportDateKeys: careKeys ?? state.careReportDateKeys,
          lastUpdated: DateTime.now(),
          clearFailure: true,
        ),
      ),
    );
  }

  Future<Set<String>?> _loadCareDateKeys({required String? classroomId, required Cancellation cancellation}) async {
    if (!_isModuleEnabled(TenantModules.dailyCare)) return const <String>{};
    final repo = _repository;
    if (repo == null || classroomId == null || classroomId.trim().isEmpty) return null;
    final res = await repo.getCareReportDateKeys(classroomId: classroomId, cancellation: cancellation);
    return res.valueOrNull;
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
