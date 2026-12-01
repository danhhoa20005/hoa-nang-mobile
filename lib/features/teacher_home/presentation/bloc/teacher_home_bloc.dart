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
import '../../domain/usecases/teacher_home_usecases.dart';

part 'teacher_home_event.dart';
part 'teacher_home_state.dart';

/// Tổng quan ngày học của giáo viên: tải song song 6 nguồn độc lập với
/// `restartable` + [Cancellation] để đổi lớp không bị dữ liệu cũ ghi đè.
class TeacherHomeBloc extends Bloc<TeacherHomeEvent, TeacherHomeState> {
  TeacherHomeBloc({
    required GetTeacherUnreadNotifications getUnreadNotifications,
    required GetTeacherClassOverview getClassOverview,
    required GetTeacherPickupOverview getPickupOverview,
    required GetClassPendingLeaves getPendingLeaves,
    required GetClassDietaryAlerts getDietaryAlerts,
    required GetTeacherOperationalAlerts getOperationalAlerts,
    DateTime Function()? clock,
    bool Function(String module)? isModuleEnabled,
  }) : _getUnread = getUnreadNotifications,
       _getClassOverview = getClassOverview,
       _getPickupOverview = getPickupOverview,
       _getPendingLeaves = getPendingLeaves,
       _getDietaryAlerts = getDietaryAlerts,
       _getOperationalAlerts = getOperationalAlerts,
       _clock = clock ?? DateTime.now,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       super(const TeacherHomeState()) {
    on<TeacherHomeLoadEvent>(_onLoad, transformer: restartable());
    on<TeacherHomeSectionRetried>(_onRetrySection, transformer: concurrent());
  }

  static bool _allEnabled(String _) => true;
  static const _moduleDisabled = ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN');

  final GetTeacherUnreadNotifications _getUnread;
  final GetTeacherClassOverview _getClassOverview;
  final GetTeacherPickupOverview _getPickupOverview;
  final GetClassPendingLeaves _getPendingLeaves;
  final GetClassDietaryAlerts _getDietaryAlerts;
  final GetTeacherOperationalAlerts _getOperationalAlerts;
  final DateTime Function() _clock;
  final bool Function(String module) _isModuleEnabled;
  Cancellation? _cancellation;

  Future<void> _onLoad(TeacherHomeLoadEvent event, Emitter<TeacherHomeState> emit) async {
    final (classroomId, isNewScope) = switch (event) {
      TeacherHomeStarted(:final classroomId) => (classroomId, classroomId != state.classroomId),
      TeacherHomeRefreshed() => (state.classroomId, false),
    };
    if (classroomId == null || classroomId.isEmpty) return;

    emit(
      isNewScope
          ? TeacherHomeState(
              classroomId: classroomId,
              unreadCount: state.unreadCount,
              classOverview: const SectionSlice(status: LoadStatus.loading),
              pickup: const SectionSlice(status: LoadStatus.loading),
              pendingLeaves: const SectionSlice(status: LoadStatus.loading),
              dietaryAlerts: const SectionSlice(status: LoadStatus.loading),
              operationalAlerts: const SectionSlice(status: LoadStatus.loading),
            )
          : state.copyWith(
              isRefreshing: true,
              clearRefreshFailure: true,
              classOverview: _markBusy(state.classOverview),
              pickup: _markBusy(state.pickup),
              pendingLeaves: _markBusy(state.pendingLeaves),
              dietaryAlerts: _markBusy(state.dietaryAlerts),
              operationalAlerts: _markBusy(state.operationalAlerts),
            ),
    );

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final todayKey = SchoolTime.todayKey(_clock());
    final results = await Future.wait([
      _isModuleEnabled(TenantModules.notifications)
          ? _getUnread(cancellation: cancellation)
          : Future<Result<int>>.value(const Result.success(0)),
      _isModuleEnabled(TenantModules.reports)
          ? _getClassOverview(classroomId, cancellation: cancellation)
          : Future<Result<ClassOverview>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.pickups)
          ? _getPickupOverview(classroomId, dateKey: todayKey, cancellation: cancellation)
          : Future<Result<PickupOverview>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.attendance)
          ? _getPendingLeaves(classroomId, cancellation: cancellation)
          : Future<Result<List<PendingLeaveItem>>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.nutrition)
          ? _getDietaryAlerts(classroomId, cancellation: cancellation)
          : Future<Result<DietaryAlertsOverview>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.reports)
          ? _getOperationalAlerts(cancellation: cancellation)
          : Future<Result<List<OperationalAlert>>>.value(const Result.failure(_moduleDisabled)),
    ]);
    if (cancellation.isCancelled || emit.isDone || state.classroomId != classroomId) return;

    final unreadResult = results[0] as Result<int>;
    final classResult = results[1] as Result<ClassOverview>;
    final pickupResult = results[2] as Result<PickupOverview>;
    final leavesResult = results[3] as Result<List<PendingLeaveItem>>;
    final dietaryResult = results[4] as Result<DietaryAlertsOverview>;
    final alertsResult = results[5] as Result<List<OperationalAlert>>;

    final (nextClass, f1) = _mergeSlice(state.classOverview, classResult, isNewScope: isNewScope);
    final (nextPickup, f2) = _mergeSlice(state.pickup, pickupResult, isNewScope: isNewScope);
    final (nextLeaves, f3) = _mergeSlice(
      state.pendingLeaves,
      leavesResult,
      isNewScope: isNewScope,
      isEmpty: (list) => list.isEmpty,
    );
    final (nextDietary, f4) = _mergeSlice(state.dietaryAlerts, dietaryResult, isNewScope: isNewScope);
    final (nextAlerts, f5) = _mergeSlice(
      state.operationalAlerts,
      alertsResult,
      isNewScope: isNewScope,
      isEmpty: (list) => list.isEmpty,
    );

    final anySucceeded =
        classResult.isSuccess ||
        pickupResult.isSuccess ||
        leavesResult.isSuccess ||
        dietaryResult.isSuccess ||
        alertsResult.isSuccess;
    final refreshFailure =
        (_isModuleEnabled(TenantModules.reports) ? f1 : null) ??
        (_isModuleEnabled(TenantModules.pickups) ? f2 : null) ??
        (_isModuleEnabled(TenantModules.attendance) ? f3 : null) ??
        (_isModuleEnabled(TenantModules.nutrition) ? f4 : null) ??
        (_isModuleEnabled(TenantModules.reports) ? f5 : null);
    emit(
      state.copyWith(
        isRefreshing: false,
        unreadCount: unreadResult.valueOrNull ?? state.unreadCount,
        classOverview: nextClass,
        pickup: nextPickup,
        pendingLeaves: nextLeaves,
        dietaryAlerts: nextDietary,
        operationalAlerts: nextAlerts,
        refreshFailure: refreshFailure,
        clearRefreshFailure: refreshFailure == null,
        lastUpdated: anySucceeded ? _clock() : state.lastUpdated,
      ),
    );
  }

  Future<void> _onRetrySection(TeacherHomeSectionRetried event, Emitter<TeacherHomeState> emit) async {
    final classroomId = state.classroomId;
    if (classroomId == null || classroomId.isEmpty) return;
    final cancellation = _cancellation;
    final todayKey = SchoolTime.todayKey(_clock());
    switch (event.section) {
      case TeacherHomeSection.classOverview:
        emit(state.copyWith(classOverview: const SectionSlice(status: LoadStatus.loading)));
        final res = await _getClassOverview(classroomId, cancellation: cancellation);
        if (_isStale(cancellation, emit, classroomId)) return;
        emit(state.copyWith(classOverview: _singleSlice(res)));
      case TeacherHomeSection.pickup:
        emit(state.copyWith(pickup: const SectionSlice(status: LoadStatus.loading)));
        final res = await _getPickupOverview(classroomId, dateKey: todayKey, cancellation: cancellation);
        if (_isStale(cancellation, emit, classroomId)) return;
        emit(state.copyWith(pickup: _singleSlice(res)));
      case TeacherHomeSection.pendingLeaves:
        emit(state.copyWith(pendingLeaves: const SectionSlice(status: LoadStatus.loading)));
        final res = await _getPendingLeaves(classroomId, cancellation: cancellation);
        if (_isStale(cancellation, emit, classroomId)) return;
        emit(state.copyWith(pendingLeaves: _singleSlice(res, isEmpty: (l) => l.isEmpty)));
      case TeacherHomeSection.dietaryAlerts:
        emit(state.copyWith(dietaryAlerts: const SectionSlice(status: LoadStatus.loading)));
        final res = await _getDietaryAlerts(classroomId, cancellation: cancellation);
        if (_isStale(cancellation, emit, classroomId)) return;
        emit(state.copyWith(dietaryAlerts: _singleSlice(res)));
      case TeacherHomeSection.operationalAlerts:
        emit(state.copyWith(operationalAlerts: const SectionSlice(status: LoadStatus.loading)));
        final res = await _getOperationalAlerts(cancellation: cancellation);
        if (_isStale(cancellation, emit, classroomId)) return;
        emit(state.copyWith(operationalAlerts: _singleSlice(res, isEmpty: (l) => l.isEmpty)));
    }
  }

  bool _isStale(Cancellation? c, Emitter<TeacherHomeState> emit, String classroomId) =>
      (c?.isCancelled ?? false) || emit.isDone || state.classroomId != classroomId;

  SectionSlice<T> _markBusy<T>(SectionSlice<T> current) => current.hasData
      ? current.copyWith(status: LoadStatus.refreshing, clearFailure: true)
      : const SectionSlice(status: LoadStatus.loading);

  (SectionSlice<T>, Failure?) _mergeSlice<T>(
    SectionSlice<T> current,
    Result<T> result, {
    required bool isNewScope,
    bool Function(T)? isEmpty,
  }) {
    return result.fold(
      (failure) {
        if (failure is CancelledFailure) return (current, null);
        if (!isNewScope && current.hasData) {
          return (current.copyWith(status: LoadStatus.success, clearFailure: true), failure);
        }
        return (SectionSlice<T>(status: LoadStatus.failure, failure: failure), null);
      },
      (data) => (
        SectionSlice<T>(status: (isEmpty?.call(data) ?? false) ? LoadStatus.empty : LoadStatus.success, data: data),
        null,
      ),
    );
  }

  SectionSlice<T> _singleSlice<T>(Result<T> result, {bool Function(T)? isEmpty}) {
    return result.fold(
      (f) => SectionSlice<T>(status: LoadStatus.failure, failure: f),
      (data) =>
          SectionSlice<T>(status: (isEmpty?.call(data) ?? false) ? LoadStatus.empty : LoadStatus.success, data: data),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
