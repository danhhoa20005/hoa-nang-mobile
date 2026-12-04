import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../../domain/repositories/parent_home_repository.dart';

part 'parent_home_event.dart';
part 'parent_home_state.dart';

/// Điều phối tải độc lập các section trang chủ phụ huynh theo bé đang chọn.
///
/// NOTE: `ParentHomeStarted`, `ParentHomeChildChanged` và `ParentHomeRefreshed`
/// dùng chung bucket `restartable()` kèm [Cancellation] + bộ đếm thế hệ để đổi con
/// hoặc làm mới luôn hủy mọi request toàn trang lẫn thử lại từng section cũ.
class ParentHomeBloc extends Bloc<ParentHomeEvent, ParentHomeState> {
  ParentHomeBloc({
    required ParentHomeRepository repository,
    DateTime Function()? clock,
    bool Function(String module)? isModuleEnabled,
  }) : _repository = repository,
       _clock = clock ?? DateTime.now,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       super(const ParentHomeState()) {
    on<ParentHomeLoadEvent>(_onLoad, transformer: restartable());
    on<ParentHomeSectionRetried>(_onRetrySection, transformer: concurrent());
  }

  static bool _allEnabled(String _) => true;
  static const _moduleDisabled = ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN');

  final ParentHomeRepository _repository;
  final DateTime Function() _clock;
  final bool Function(String module) _isModuleEnabled;

  Cancellation? _cancellation;
  final Map<ParentHomeSection, Cancellation> _sectionCancels = {};
  final Map<ParentHomeSection, int> _sectionGens = {};
  int _loadGen = 0;

  Future<void> _onLoad(ParentHomeLoadEvent event, Emitter<ParentHomeState> emit) async {
    final (studentId, classroomId, isRefresh) = switch (event) {
      ParentHomeStarted(:final studentId, :final classroomId) => (studentId, classroomId, false),
      ParentHomeChildChanged(:final studentId, :final classroomId) => (studentId, classroomId, false),
      ParentHomeRefreshed() => (state.studentId, state.classroomId, true),
    };
    if (studentId == null || studentId.isEmpty) return;

    final loadGen = ++_loadGen;
    _cancellation?.cancel();
    _cancelAllSections();
    final cancellation = _cancellation = Cancellation();
    final keepContent = isRefresh && studentId == state.studentId;
    final previous = keepContent ? state : ParentHomeState(studentId: studentId, classroomId: classroomId);

    emit(
      ParentHomeState(
        studentId: studentId,
        classroomId: classroomId,
        unreadCount: state.unreadCount,
        attendance: previous.attendance.toLoadingOrRefreshing(keepContent),
        care: previous.care.toLoadingOrRefreshing(keepContent),
        menu: previous.menu.toLoadingOrRefreshing(keepContent),
        tuition: previous.tuition.toLoadingOrRefreshing(keepContent),
        announcements: previous.announcements.toLoadingOrRefreshing(keepContent),
        isRefreshing: true,
        lastUpdated: previous.lastUpdated,
      ),
    );

    final now = _clock();
    final today = SchoolTime.toSchool(now);
    final todayKey = SchoolTime.dateKey(today);

    final (unreadRes, attendanceRes, careRes, menuRes, tuitionRes, announcementsRes) = await (
      _isModuleEnabled(TenantModules.notifications)
          ? _repository.getUnreadNotifications(cancellation: cancellation)
          : Future<Result<int>>.value(const Result.success(0)),
      _isModuleEnabled(TenantModules.attendance)
          ? _repository.getTodayAttendance(studentId: studentId, todayKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayAttendance?>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.dailyCare)
          ? _repository.getTodayCareReport(
              studentId: studentId,
              classroomId: classroomId,
              todayKey: todayKey,
              cancellation: cancellation,
            )
          : Future<Result<TodayCareSummary?>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.nutrition)
          ? _repository.getTodayMenu(classroomId: classroomId, today: today, cancellation: cancellation)
          : Future<Result<TodayMenuSummary?>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.finance)
          ? _repository.getTuitionDue(studentId: studentId, cancellation: cancellation)
          : Future<Result<TuitionDueSummary>>.value(const Result.failure(_moduleDisabled)),
      TenantModules.announcementsAnyOf.any(_isModuleEnabled)
          ? _repository.getRecentAnnouncements(classroomId: classroomId, cancellation: cancellation)
          : Future<Result<List<HomeAnnouncementItem>>>.value(const Result.failure(_moduleDisabled)),
    ).wait;

    if (emit.isDone || cancellation.isCancelled || _loadGen != loadGen) return;

    final stampedAt = _clock();
    final nextAttendance = _resolveNullable(
      attendanceRes,
      previous.attendance,
      keepContent: keepContent,
      stampedAt: stampedAt,
    );
    final nextCare = _resolveNullable(careRes, previous.care, keepContent: keepContent, stampedAt: stampedAt);
    final nextMenu = _resolveNullable(menuRes, previous.menu, keepContent: keepContent, stampedAt: stampedAt);
    final nextTuition = _resolveTuition(tuitionRes, previous.tuition, keepContent: keepContent, stampedAt: stampedAt);
    final nextAnnouncements = _resolveList(
      announcementsRes,
      previous.announcements,
      keepContent: keepContent,
      stampedAt: stampedAt,
    );

    final anySucceeded =
        attendanceRes.isSuccess ||
        careRes.isSuccess ||
        menuRes.isSuccess ||
        tuitionRes.isSuccess ||
        announcementsRes.isSuccess;

    final refreshFailure = keepContent
        ? _firstFailure([
            if (_isModuleEnabled(TenantModules.attendance)) nextAttendance.failure,
            if (_isModuleEnabled(TenantModules.dailyCare)) nextCare.failure,
            if (_isModuleEnabled(TenantModules.nutrition)) nextMenu.failure,
            if (_isModuleEnabled(TenantModules.finance)) nextTuition.failure,
            if (TenantModules.announcementsAnyOf.any(_isModuleEnabled)) nextAnnouncements.failure,
          ])
        : null;

    emit(
      ParentHomeState(
        studentId: studentId,
        classroomId: classroomId,
        unreadCount: unreadRes.valueOrNull ?? state.unreadCount,
        attendance: nextAttendance,
        care: nextCare,
        menu: nextMenu,
        tuition: nextTuition,
        announcements: nextAnnouncements,
        isRefreshing: false,
        refreshFailure: refreshFailure,
        lastUpdated: anySucceeded ? stampedAt : previous.lastUpdated,
      ),
    );
  }

  Future<void> _onRetrySection(ParentHomeSectionRetried event, Emitter<ParentHomeState> emit) async {
    final studentId = state.studentId;
    final classroomId = state.classroomId;
    if (studentId == null || studentId.isEmpty) return;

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

    final now = _clock();
    final today = SchoolTime.toSchool(now);
    final todayKey = SchoolTime.dateKey(today);

    try {
      switch (section) {
        case ParentHomeSection.attendance:
          final previous = state.attendance;
          emit(state.copyWith(attendance: const HomeSectionState(status: LoadStatus.loading)));
          final res = await _repository.getTodayAttendance(
            studentId: studentId,
            todayKey: todayKey,
            cancellation: cancellation,
          );
          if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
            return;
          }
          final stampedAt = _clock();
          emit(
            state.copyWith(
              attendance: _resolveNullable(res, previous, keepContent: false, stampedAt: stampedAt),
              lastUpdated: res.isSuccess ? stampedAt : null,
              clearRefreshFailure: res.isSuccess,
            ),
          );
        case ParentHomeSection.care:
          final previous = state.care;
          emit(state.copyWith(care: const HomeSectionState(status: LoadStatus.loading)));
          final res = await _repository.getTodayCareReport(
            studentId: studentId,
            classroomId: classroomId,
            todayKey: todayKey,
            cancellation: cancellation,
          );
          if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
            return;
          }
          final stampedAt = _clock();
          emit(
            state.copyWith(
              care: _resolveNullable(res, previous, keepContent: false, stampedAt: stampedAt),
              lastUpdated: res.isSuccess ? stampedAt : null,
              clearRefreshFailure: res.isSuccess,
            ),
          );
        case ParentHomeSection.menu:
          final previous = state.menu;
          emit(state.copyWith(menu: const HomeSectionState(status: LoadStatus.loading)));
          final res = await _repository.getTodayMenu(
            classroomId: classroomId,
            today: today,
            cancellation: cancellation,
          );
          if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
            return;
          }
          final stampedAt = _clock();
          emit(
            state.copyWith(
              menu: _resolveNullable(res, previous, keepContent: false, stampedAt: stampedAt),
              lastUpdated: res.isSuccess ? stampedAt : null,
              clearRefreshFailure: res.isSuccess,
            ),
          );
        case ParentHomeSection.tuition:
          final previous = state.tuition;
          emit(state.copyWith(tuition: const HomeSectionState(status: LoadStatus.loading)));
          final res = await _repository.getTuitionDue(studentId: studentId, cancellation: cancellation);
          if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
            return;
          }
          final stampedAt = _clock();
          emit(
            state.copyWith(
              tuition: _resolveTuition(res, previous, keepContent: false, stampedAt: stampedAt),
              lastUpdated: res.isSuccess ? stampedAt : null,
              clearRefreshFailure: res.isSuccess,
            ),
          );
        case ParentHomeSection.announcements:
          final previous = state.announcements;
          emit(state.copyWith(announcements: const HomeSectionState(status: LoadStatus.loading)));
          final res = await _repository.getRecentAnnouncements(classroomId: classroomId, cancellation: cancellation);
          if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
            return;
          }
          final stampedAt = _clock();
          emit(
            state.copyWith(
              announcements: _resolveList(res, previous, keepContent: false, stampedAt: stampedAt),
              lastUpdated: res.isSuccess ? stampedAt : null,
              clearRefreshFailure: res.isSuccess,
            ),
          );
      }
    } finally {
      if (identical(_sectionCancels[section], cancellation)) {
        _sectionCancels.remove(section);
      }
    }
  }

  bool _isSectionModuleEnabled(ParentHomeSection section) => switch (section) {
    ParentHomeSection.attendance => _isModuleEnabled(TenantModules.attendance),
    ParentHomeSection.care => _isModuleEnabled(TenantModules.dailyCare),
    ParentHomeSection.menu => _isModuleEnabled(TenantModules.nutrition),
    ParentHomeSection.tuition => _isModuleEnabled(TenantModules.finance),
    ParentHomeSection.announcements => TenantModules.announcementsAnyOf.any(_isModuleEnabled),
  };

  ParentHomeState _withSectionFailure(ParentHomeSection section, Failure failure) => switch (section) {
    ParentHomeSection.attendance => state.copyWith(
      attendance: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.care => state.copyWith(
      care: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.menu => state.copyWith(
      menu: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.tuition => state.copyWith(
      tuition: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.announcements => state.copyWith(
      announcements: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
  };

  bool _isRetryStale({
    required ParentHomeSection section,
    required Cancellation c,
    required int gen,
    required int loadGen,
    required Emitter<ParentHomeState> emit,
    required String id,
  }) => emit.isDone || c.isCancelled || _sectionGens[section] != gen || _loadGen != loadGen || state.studentId != id;

  void _cancelAllSections() {
    for (final c in _sectionCancels.values) {
      c.cancel();
    }
    _sectionCancels.clear();
  }

  HomeSectionState<T> _resolveNullable<T>(
    Result<T?> result,
    HomeSectionState<T> previous, {
    required bool keepContent,
    required DateTime stampedAt,
  }) {
    return result.fold(
      (failure) => failure is CancelledFailure ? previous : previous.onFailure(failure, keepContent: keepContent),
      (value) => value == null
          ? HomeSectionState<T>(status: LoadStatus.empty, updatedAt: stampedAt)
          : HomeSectionState<T>(status: LoadStatus.success, data: value, updatedAt: stampedAt),
    );
  }

  HomeSectionState<TuitionDueSummary> _resolveTuition(
    Result<TuitionDueSummary> result,
    HomeSectionState<TuitionDueSummary> previous, {
    required bool keepContent,
    required DateTime stampedAt,
  }) {
    return result.fold(
      (failure) => failure is CancelledFailure ? previous : previous.onFailure(failure, keepContent: keepContent),
      (value) => value.totalInvoices == 0
          ? HomeSectionState<TuitionDueSummary>(status: LoadStatus.empty, updatedAt: stampedAt)
          : HomeSectionState<TuitionDueSummary>(status: LoadStatus.success, data: value, updatedAt: stampedAt),
    );
  }

  HomeSectionState<List<HomeAnnouncementItem>> _resolveList(
    Result<List<HomeAnnouncementItem>> result,
    HomeSectionState<List<HomeAnnouncementItem>> previous, {
    required bool keepContent,
    required DateTime stampedAt,
  }) {
    return result.fold(
      (failure) => failure is CancelledFailure ? previous : previous.onFailure(failure, keepContent: keepContent),
      (value) => value.isEmpty
          ? HomeSectionState<List<HomeAnnouncementItem>>(status: LoadStatus.empty, updatedAt: stampedAt)
          : HomeSectionState<List<HomeAnnouncementItem>>(status: LoadStatus.success, data: value, updatedAt: stampedAt),
    );
  }

  Failure? _firstFailure(List<Failure?> failures) {
    for (final f in failures) {
      if (f != null && f is! CancelledFailure) return f;
    }
    return null;
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _cancelAllSections();
    return super.close();
  }
}
