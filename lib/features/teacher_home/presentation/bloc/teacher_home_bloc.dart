import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../domain/repositories/teacher_home_repository.dart';

part 'teacher_home_event.dart';
part 'teacher_home_state.dart';

/// Tổng quan ngày học của giáo viên: tải song song các nguồn độc lập với
/// `restartable` + [Cancellation] + bộ đếm thế hệ để đổi lớp hoặc làm mới
/// luôn hủy mọi request toàn trang lẫn thử lại từng section cũ.
class TeacherHomeBloc extends Bloc<TeacherHomeEvent, TeacherHomeState> {
  TeacherHomeBloc({
    required TeacherHomeRepository repository,
    DateTime Function()? clock,
    bool Function(String module)? isModuleEnabled,
  }) : _repository = repository,
       _clock = clock ?? DateTime.now,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       super(const TeacherHomeState()) {
    on<TeacherHomeLoadEvent>(_onLoad, transformer: restartable());
    on<TeacherHomeSectionRetried>(_onRetrySection, transformer: concurrent());
  }

  static bool _allEnabled(String _) => true;
  static const _moduleDisabled = ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN');

  final TeacherHomeRepository _repository;
  final DateTime Function() _clock;
  final bool Function(String module) _isModuleEnabled;
  Cancellation? _cancellation;
  final Map<TeacherHomeSection, Cancellation> _sectionCancels = {};
  final Map<TeacherHomeSection, int> _sectionGens = {};
  int? _fallbackStudentCount;
  String _className = '';
  int _loadGen = 0;

  Future<void> _onLoad(TeacherHomeLoadEvent event, Emitter<TeacherHomeState> emit) async {
    if (event is TeacherHomeCleared) {
      _loadGen++;
      _fallbackStudentCount = null;
      _className = '';
      _cancellation?.cancel();
      _cancelAllSections();
      emit(const TeacherHomeState());
      return;
    }

    if (event is TeacherHomeStarted) {
      _fallbackStudentCount = event.fallbackStudentCount;
      _className = event.className;
    }

    final (classroomId, isNewScope) = switch (event) {
      TeacherHomeStarted(:final classroomId) => (classroomId, classroomId != state.classroomId),
      TeacherHomeRefreshed() => (state.classroomId, false),
      TeacherHomeCleared() => (null, true),
    };
    if (classroomId == null || classroomId.isEmpty) return;

    final loadGen = ++_loadGen;
    _cancellation?.cancel();
    _cancelAllSections();
    final cancellation = _cancellation = Cancellation();
    final previous = isNewScope ? const TeacherHomeState() : state;

    emit(
      isNewScope
          ? TeacherHomeState(
              classroomId: classroomId,
              unreadCount: state.unreadCount,
              classOverview: const SectionSlice(status: LoadStatus.loading),
              todayCare: const SectionSlice(status: LoadStatus.loading),
              pickup: const SectionSlice(status: LoadStatus.loading),
              pendingLeaves: const SectionSlice(status: LoadStatus.loading),
              dietaryAlerts: const SectionSlice(status: LoadStatus.loading),
              operationalAlerts: const SectionSlice(status: LoadStatus.loading),
            )
          : state.copyWith(
              isRefreshing: true,
              clearRefreshFailure: true,
              classOverview: _markBusy(state.classOverview),
              todayCare: _markBusy(state.todayCare),
              pickup: _markBusy(state.pickup),
              pendingLeaves: _markBusy(state.pendingLeaves),
              dietaryAlerts: _markBusy(state.dietaryAlerts),
              operationalAlerts: _markBusy(state.operationalAlerts),
            ),
    );

    final todayKey = SchoolTime.todayKey(_clock());
    final (unreadResult, classResult, careResult, pickupResult, leavesResult, dietaryResult, alertsResult) = await (
      _isModuleEnabled(TenantModules.notifications)
          ? _repository.getUnreadNotificationCount(cancellation: cancellation)
          : Future<Result<int>>.value(const Result.success(0)),
      _fetchClassOverview(classroomId, dateKey: todayKey, cancellation: cancellation),
      _isModuleEnabled(TenantModules.dailyCare)
          ? _repository.getTodayCareOverview(classroomId, dateKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayCareOverview>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.pickups)
          ? _repository.getPickupOverview(classroomId, dateKey: todayKey, cancellation: cancellation)
          : Future<Result<PickupOverview>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.attendance)
          ? _repository.getPendingLeaves(classroomId, cancellation: cancellation)
          : Future<Result<List<PendingLeaveItem>>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.nutrition)
          ? _repository.getDietaryAlerts(classroomId, cancellation: cancellation)
          : Future<Result<DietaryAlertsOverview>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.reports)
          ? _repository.getOperationalAlerts(cancellation: cancellation)
          : Future<Result<List<OperationalAlert>>>.value(const Result.failure(_moduleDisabled)),
    ).wait;

    if (cancellation.isCancelled || _loadGen != loadGen || emit.isDone || state.classroomId != classroomId) return;

    final stampedAt = _clock();
    final (nextClass, f1) = _mergeSlice(
      previous.classOverview,
      classResult,
      isNewScope: isNewScope,
      stampedAt: stampedAt,
    );
    final (nextCare, fCare) = _mergeSlice(previous.todayCare, careResult, isNewScope: isNewScope, stampedAt: stampedAt);
    final (nextPickup, f2) = _mergeSlice(previous.pickup, pickupResult, isNewScope: isNewScope, stampedAt: stampedAt);
    final (nextLeaves, f3) = _mergeSlice(
      previous.pendingLeaves,
      leavesResult,
      isNewScope: isNewScope,
      stampedAt: stampedAt,
      isEmpty: (list) => list.isEmpty,
    );
    final (nextDietary, f4) = _mergeSlice(
      previous.dietaryAlerts,
      dietaryResult,
      isNewScope: isNewScope,
      stampedAt: stampedAt,
    );
    final (nextAlerts, f5) = _mergeSlice(
      previous.operationalAlerts,
      alertsResult,
      isNewScope: isNewScope,
      stampedAt: stampedAt,
      isEmpty: (list) => list.isEmpty,
    );

    final refreshFailure =
        (_isSectionModuleEnabled(TeacherHomeSection.classOverview) ? f1 : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.todayCare) ? fCare : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.pickup) ? f2 : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.pendingLeaves) ? f3 : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.dietaryAlerts) ? f4 : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.operationalAlerts) ? f5 : null);

    final candidate = state.copyWith(
      isRefreshing: false,
      unreadCount: unreadResult.valueOrNull ?? state.unreadCount,
      classOverview: nextClass,
      todayCare: nextCare,
      pickup: nextPickup,
      pendingLeaves: nextLeaves,
      dietaryAlerts: nextDietary,
      operationalAlerts: nextAlerts,
      refreshFailure: refreshFailure,
      clearRefreshFailure: refreshFailure == null,
    );
    final allHealthy = _allEnabledSlicesHealthy(candidate);
    emit(candidate.copyWith(lastUpdated: allHealthy ? stampedAt : previous.lastUpdated));
  }

  Future<Result<ClassOverview>> _fetchClassOverview(
    String classroomId, {
    required String dateKey,
    required Cancellation cancellation,
  }) async {
    if (_isModuleEnabled(TenantModules.reports)) {
      final reportRes = await _repository.getClassOverview(classroomId, cancellation: cancellation);
      final err = reportRes.failureOrNull;
      final isDeadTransportOrSession =
          err is TimeoutFailure ||
          err is NetworkFailure ||
          err is MaintenanceFailure ||
          err is CancelledFailure ||
          (err?.isSessionInvalidated ?? false);
      final canFallbackToAttendance = err != null && !isDeadTransportOrSession;
      if (reportRes.isSuccess ||
          cancellation.isCancelled ||
          !canFallbackToAttendance ||
          !_isModuleEnabled(TenantModules.attendance)) {
        return reportRes;
      }
    }
    if (_isModuleEnabled(TenantModules.attendance)) {
      return _repository.getAttendanceClassOverview(
        classroomId,
        dateKey: dateKey,
        canReadStudents: _isModuleEnabled(TenantModules.students),
        fallbackStudentCount: _fallbackStudentCount,
        className: _className,
        cancellation: cancellation,
      );
    }
    return const Result.failure(_moduleDisabled);
  }

  Future<void> _onRetrySection(TeacherHomeSectionRetried event, Emitter<TeacherHomeState> emit) async {
    final classroomId = state.classroomId;
    if (classroomId == null || classroomId.isEmpty) return;

    final section = event.section;
    if (!_isSectionModuleEnabled(section)) {
      emit(_withSectionFailure(section, _moduleDisabled));
      return;
    }

    _sectionCancels[section]?.cancel();
    final cancellation = _sectionCancels[section] = Cancellation();
    final gen = (_sectionGens[section] ?? 0) + 1;
    _sectionGens[section] = gen;
    final loadGen = _loadGen;
    final todayKey = SchoolTime.todayKey(_clock());

    try {
      await _executeSectionRetry(
        section: section,
        classroomId: classroomId,
        todayKey: todayKey,
        cancellation: cancellation,
        gen: gen,
        loadGen: loadGen,
        emit: emit,
      );
    } finally {
      if (identical(_sectionCancels[section], cancellation)) {
        _sectionCancels.remove(section);
      }
    }
  }

  Future<void> _executeSectionRetry({
    required TeacherHomeSection section,
    required String classroomId,
    required String todayKey,
    required Cancellation cancellation,
    required int gen,
    required int loadGen,
    required Emitter<TeacherHomeState> emit,
  }) async {
    switch (section) {
      case TeacherHomeSection.classOverview:
        final previous = state.classOverview;
        emit(state.copyWith(classOverview: _markBusy(previous)));
        final res = await _fetchClassOverview(classroomId, dateKey: todayKey, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: classroomId)) {
          return;
        }
        final stampedAt = _clock();
        _emitRetriedState(
          emit,
          state.copyWith(
            classOverview: _singleSlice(res, previous: previous, stampedAt: stampedAt),
          ),
          stampedAt,
        );
      case TeacherHomeSection.todayCare:
        final previous = state.todayCare;
        emit(state.copyWith(todayCare: _markBusy(previous)));
        final res = await _repository.getTodayCareOverview(classroomId, dateKey: todayKey, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: classroomId)) {
          return;
        }
        final stampedAt = _clock();
        _emitRetriedState(
          emit,
          state.copyWith(
            todayCare: _singleSlice(res, previous: previous, stampedAt: stampedAt),
          ),
          stampedAt,
        );
      case TeacherHomeSection.pickup:
        final previous = state.pickup;
        emit(state.copyWith(pickup: _markBusy(previous)));
        final res = await _repository.getPickupOverview(classroomId, dateKey: todayKey, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: classroomId)) {
          return;
        }
        final stampedAt = _clock();
        _emitRetriedState(
          emit,
          state.copyWith(
            pickup: _singleSlice(res, previous: previous, stampedAt: stampedAt),
          ),
          stampedAt,
        );
      case TeacherHomeSection.pendingLeaves:
        final previous = state.pendingLeaves;
        emit(state.copyWith(pendingLeaves: _markBusy(previous)));
        final res = await _repository.getPendingLeaves(classroomId, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: classroomId)) {
          return;
        }
        final stampedAt = _clock();
        _emitRetriedState(
          emit,
          state.copyWith(
            pendingLeaves: _singleSlice(res, previous: previous, stampedAt: stampedAt, isEmpty: (l) => l.isEmpty),
          ),
          stampedAt,
        );
      case TeacherHomeSection.dietaryAlerts:
        final previous = state.dietaryAlerts;
        emit(state.copyWith(dietaryAlerts: _markBusy(previous)));
        final res = await _repository.getDietaryAlerts(classroomId, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: classroomId)) {
          return;
        }
        final stampedAt = _clock();
        _emitRetriedState(
          emit,
          state.copyWith(
            dietaryAlerts: _singleSlice(res, previous: previous, stampedAt: stampedAt),
          ),
          stampedAt,
        );
      case TeacherHomeSection.operationalAlerts:
        final previous = state.operationalAlerts;
        emit(state.copyWith(operationalAlerts: _markBusy(previous)));
        final res = await _repository.getOperationalAlerts(cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: classroomId)) {
          return;
        }
        final stampedAt = _clock();
        _emitRetriedState(
          emit,
          state.copyWith(
            operationalAlerts: _singleSlice(res, previous: previous, stampedAt: stampedAt, isEmpty: (l) => l.isEmpty),
          ),
          stampedAt,
        );
    }
  }

  void _emitRetriedState(Emitter<TeacherHomeState> emit, TeacherHomeState next, DateTime stampedAt) {
    final remainingFailure = _firstEnabledSliceFailure(next);
    final allHealthy = _allEnabledSlicesHealthy(next);
    emit(
      next.copyWith(
        lastUpdated: allHealthy ? stampedAt : state.lastUpdated,
        clearRefreshFailure: remainingFailure == null,
      ),
    );
  }

  Failure? _firstEnabledSliceFailure(TeacherHomeState s) {
    return (_isSectionModuleEnabled(TeacherHomeSection.classOverview) ? s.classOverview.failure : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.todayCare) ? s.todayCare.failure : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.pickup) ? s.pickup.failure : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.pendingLeaves) ? s.pendingLeaves.failure : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.dietaryAlerts) ? s.dietaryAlerts.failure : null) ??
        (_isSectionModuleEnabled(TeacherHomeSection.operationalAlerts) ? s.operationalAlerts.failure : null);
  }

  bool _allEnabledSlicesHealthy(TeacherHomeState s) {
    var anyEnabled = false;
    for (final (section, status, failure) in [
      (TeacherHomeSection.classOverview, s.classOverview.status, s.classOverview.failure),
      (TeacherHomeSection.todayCare, s.todayCare.status, s.todayCare.failure),
      (TeacherHomeSection.pickup, s.pickup.status, s.pickup.failure),
      (TeacherHomeSection.pendingLeaves, s.pendingLeaves.status, s.pendingLeaves.failure),
      (TeacherHomeSection.dietaryAlerts, s.dietaryAlerts.status, s.dietaryAlerts.failure),
      (TeacherHomeSection.operationalAlerts, s.operationalAlerts.status, s.operationalAlerts.failure),
    ]) {
      if (!_isSectionModuleEnabled(section)) continue;
      anyEnabled = true;
      if (failure != null || (status != LoadStatus.success && status != LoadStatus.empty)) {
        return false;
      }
    }
    return anyEnabled;
  }

  bool _isSectionModuleEnabled(TeacherHomeSection section) => switch (section) {
    TeacherHomeSection.classOverview =>
      _isModuleEnabled(TenantModules.reports) || _isModuleEnabled(TenantModules.attendance),
    TeacherHomeSection.todayCare => _isModuleEnabled(TenantModules.dailyCare),
    TeacherHomeSection.pickup => _isModuleEnabled(TenantModules.pickups),
    TeacherHomeSection.pendingLeaves => _isModuleEnabled(TenantModules.attendance),
    TeacherHomeSection.dietaryAlerts => _isModuleEnabled(TenantModules.nutrition),
    TeacherHomeSection.operationalAlerts => _isModuleEnabled(TenantModules.reports),
  };

  TeacherHomeState _withSectionFailure(TeacherHomeSection section, Failure failure) => switch (section) {
    TeacherHomeSection.classOverview => state.copyWith(
      classOverview: SectionSlice(status: LoadStatus.failure, failure: failure),
    ),
    TeacherHomeSection.todayCare => state.copyWith(
      todayCare: SectionSlice(status: LoadStatus.failure, failure: failure),
    ),
    TeacherHomeSection.pickup => state.copyWith(
      pickup: SectionSlice(status: LoadStatus.failure, failure: failure),
    ),
    TeacherHomeSection.pendingLeaves => state.copyWith(
      pendingLeaves: SectionSlice(status: LoadStatus.failure, failure: failure),
    ),
    TeacherHomeSection.dietaryAlerts => state.copyWith(
      dietaryAlerts: SectionSlice(status: LoadStatus.failure, failure: failure),
    ),
    TeacherHomeSection.operationalAlerts => state.copyWith(
      operationalAlerts: SectionSlice(status: LoadStatus.failure, failure: failure),
    ),
  };

  bool _isRetryStale({
    required TeacherHomeSection section,
    required Cancellation c,
    required int gen,
    required int loadGen,
    required Emitter<TeacherHomeState> emit,
    required String id,
  }) => emit.isDone || c.isCancelled || _sectionGens[section] != gen || _loadGen != loadGen || state.classroomId != id;

  void _cancelAllSections() {
    for (final c in _sectionCancels.values) {
      c.cancel();
    }
    _sectionCancels.clear();
  }

  SectionSlice<T> _markBusy<T>(SectionSlice<T> current) => current.hasData
      ? current.copyWith(status: LoadStatus.refreshing, clearFailure: true)
      : const SectionSlice(status: LoadStatus.loading);

  (SectionSlice<T>, Failure?) _mergeSlice<T>(
    SectionSlice<T> current,
    Result<T> result, {
    required bool isNewScope,
    required DateTime stampedAt,
    bool Function(T)? isEmpty,
  }) {
    return result.fold(
      (failure) {
        if (failure is CancelledFailure) return (current, null);
        if (!isNewScope && current.hasData) {
          return (current.copyWith(status: LoadStatus.success, failure: failure), failure);
        }
        return (SectionSlice<T>(status: LoadStatus.failure, failure: failure), null);
      },
      (data) => (
        SectionSlice<T>(
          status: (isEmpty?.call(data) ?? false) ? LoadStatus.empty : LoadStatus.success,
          data: data,
          updatedAt: stampedAt,
        ),
        null,
      ),
    );
  }

  SectionSlice<T> _singleSlice<T>(
    Result<T> result, {
    required SectionSlice<T> previous,
    required DateTime stampedAt,
    bool Function(T)? isEmpty,
  }) {
    return result.fold(
      (f) {
        if (f is CancelledFailure) return previous;
        if (previous.hasData) return previous.copyWith(status: LoadStatus.success, failure: f);
        return SectionSlice<T>(status: LoadStatus.failure, failure: f);
      },
      (data) => SectionSlice<T>(
        status: (isEmpty?.call(data) ?? false) ? LoadStatus.empty : LoadStatus.success,
        data: data,
        updatedAt: stampedAt,
      ),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _cancelAllSections();
    return super.close();
  }
}
