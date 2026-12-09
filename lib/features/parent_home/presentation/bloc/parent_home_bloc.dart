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
    final canDailyCare = _isModuleEnabled(TenantModules.dailyCare);
    final canPersonalCare = canDailyCare && _isModuleEnabled(TenantModules.students);
    final canPickup = _isModuleEnabled(TenantModules.pickups);

    emit(
      ParentHomeState(
        studentId: studentId,
        classroomId: classroomId,
        unreadCount: state.unreadCount,
        attendance: previous.attendance.toLoadingOrRefreshing(keepContent),
        personalCare: canPersonalCare
            ? previous.personalCare.toLoadingOrRefreshing(keepContent)
            : const HomeSectionState(),
        classCare: canDailyCare ? previous.classCare.toLoadingOrRefreshing(keepContent) : const HomeSectionState(),
        todayPickup: canPickup ? previous.todayPickup.toLoadingOrRefreshing(keepContent) : const HomeSectionState(),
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

    final (
      unreadRes,
      attendanceRes,
      personalCareRes,
      classCareRes,
      pickupRes,
      menuRes,
      tuitionRes,
      announcementsRes,
    ) = await (
      _isModuleEnabled(TenantModules.notifications)
          ? _repository.getUnreadNotifications(cancellation: cancellation)
          : Future<Result<int>>.value(const Result.success(0)),
      _isModuleEnabled(TenantModules.attendance)
          ? _repository.getTodayAttendance(studentId: studentId, todayKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayAttendance?>>.value(const Result.failure(_moduleDisabled)),
      canPersonalCare
          ? _repository.getTodayPersonalCare(studentId: studentId, todayKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayPersonalCare?>>.value(const Result.failure(_moduleDisabled)),
      canDailyCare
          ? _repository.getTodayClassCare(
              studentId: studentId,
              classroomId: classroomId,
              todayKey: todayKey,
              cancellation: cancellation,
            )
          : Future<Result<TodayClassCare?>>.value(const Result.failure(_moduleDisabled)),
      canPickup
          ? _repository.getTodayPickup(studentId: studentId, todayKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayPickupStatus?>>.value(const Result.failure(_moduleDisabled)),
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
    final nextPersonalCare = _resolveNullable(
      personalCareRes,
      previous.personalCare,
      keepContent: keepContent,
      stampedAt: stampedAt,
    );
    final nextClassCare = _resolveNullable(
      classCareRes,
      previous.classCare,
      keepContent: keepContent,
      stampedAt: stampedAt,
    );
    final nextPickup = _resolveNullable(
      pickupRes,
      previous.todayPickup,
      keepContent: keepContent,
      stampedAt: stampedAt,
    );
    final nextMenu = _resolveNullable(menuRes, previous.menu, keepContent: keepContent, stampedAt: stampedAt);
    final nextTuition = _resolveTuition(tuitionRes, previous.tuition, keepContent: keepContent, stampedAt: stampedAt);
    final nextAnnouncements = _resolveList(
      announcementsRes,
      previous.announcements,
      keepContent: keepContent,
      stampedAt: stampedAt,
    );

    final candidate = ParentHomeState(
      studentId: studentId,
      classroomId: classroomId,
      unreadCount: unreadRes.valueOrNull ?? state.unreadCount,
      attendance: nextAttendance,
      personalCare: nextPersonalCare,
      classCare: nextClassCare,
      todayPickup: nextPickup,
      menu: nextMenu,
      tuition: nextTuition,
      announcements: nextAnnouncements,
      isRefreshing: false,
      lastUpdated: previous.lastUpdated,
    );

    final firstFail = _firstEnabledFailure(candidate);
    final allEnabledSucceeded = _hasAnyEnabledSection() && firstFail == null;

    emit(
      candidate.copyWith(
        refreshFailure: keepContent ? firstFail : null,
        clearRefreshFailure: !keepContent || firstFail == null,
        lastUpdated: allEnabledSucceeded ? stampedAt : previous.lastUpdated,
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

    try {
      await _executeSectionRetry(
        section: section,
        studentId: studentId,
        classroomId: classroomId,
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
    required ParentHomeSection section,
    required String studentId,
    required String? classroomId,
    required Cancellation cancellation,
    required int gen,
    required int loadGen,
    required Emitter<ParentHomeState> emit,
  }) async {
    final today = SchoolTime.toSchool(_clock());
    final todayKey = SchoolTime.dateKey(today);

    switch (section) {
      case ParentHomeSection.attendance:
        final previous = state.attendance;
        emit(state.copyWith(attendance: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getTodayAttendance(
          studentId: studentId,
          todayKey: todayKey,
          cancellation: cancellation,
        );
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveNullable(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: state.copyWith(attendance: resolved),
          remainingFailure: _firstEnabledFailure(state.copyWith(attendance: resolved)),
          allHealthy:
              res.isSuccess &&
              _hasAnyEnabledSection() &&
              _firstEnabledFailure(state.copyWith(attendance: resolved)) == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.personalCare:
        final previous = state.personalCare;
        emit(state.copyWith(personalCare: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getTodayPersonalCare(
          studentId: studentId,
          todayKey: todayKey,
          cancellation: cancellation,
        );
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveNullable(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        final updated = state.copyWith(personalCare: resolved);
        final rem = _firstEnabledFailure(updated);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: res.isSuccess && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.classCare:
        final previous = state.classCare;
        emit(state.copyWith(classCare: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getTodayClassCare(
          studentId: studentId,
          classroomId: classroomId,
          todayKey: todayKey,
          cancellation: cancellation,
        );
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveNullable(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        final updated = state.copyWith(classCare: resolved);
        final rem = _firstEnabledFailure(updated);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: res.isSuccess && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.pickup:
        final previous = state.todayPickup;
        emit(state.copyWith(todayPickup: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getTodayPickup(
          studentId: studentId,
          todayKey: todayKey,
          cancellation: cancellation,
        );
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveNullable(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        final updated = state.copyWith(todayPickup: resolved);
        final rem = _firstEnabledFailure(updated);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: res.isSuccess && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.care:
        final prevPersonal = state.personalCare;
        final prevClass = state.classCare;
        final canPersonal = _isModuleEnabled(TenantModules.students);
        emit(
          state.copyWith(
            personalCare: canPersonal ? prevPersonal.toLoadingOrRefreshing(prevPersonal.status.hasContent) : null,
            classCare: prevClass.toLoadingOrRefreshing(prevClass.status.hasContent),
          ),
        );
        final (personalRes, classRes) = await (
          canPersonal
              ? _repository.getTodayPersonalCare(studentId: studentId, todayKey: todayKey, cancellation: cancellation)
              : Future<Result<TodayPersonalCare?>>.value(const Result.failure(_moduleDisabled)),
          _repository.getTodayClassCare(
            studentId: studentId,
            classroomId: classroomId,
            todayKey: todayKey,
            cancellation: cancellation,
          ),
        ).wait;
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final nextPersonal = canPersonal
            ? _resolveNullable(
                personalRes,
                prevPersonal,
                keepContent: prevPersonal.status.hasContent,
                stampedAt: stampedAt,
              )
            : state.personalCare;
        final nextClass = _resolveNullable(
          classRes,
          prevClass,
          keepContent: prevClass.status.hasContent,
          stampedAt: stampedAt,
        );
        final updated = state.copyWith(personalCare: nextPersonal, classCare: nextClass);
        final rem = _firstEnabledFailure(updated);
        final ok = classRes.isSuccess && (!canPersonal || personalRes.isSuccess);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: ok && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.menu:
        final previous = state.menu;
        emit(state.copyWith(menu: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getTodayMenu(classroomId: classroomId, today: today, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveNullable(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        final updated = state.copyWith(menu: resolved);
        final rem = _firstEnabledFailure(updated);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: res.isSuccess && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.tuition:
        final previous = state.tuition;
        emit(state.copyWith(tuition: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getTuitionDue(studentId: studentId, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveTuition(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        final updated = state.copyWith(tuition: resolved);
        final rem = _firstEnabledFailure(updated);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: res.isSuccess && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );

      case ParentHomeSection.announcements:
        final previous = state.announcements;
        emit(state.copyWith(announcements: previous.toLoadingOrRefreshing(previous.status.hasContent)));
        final res = await _repository.getRecentAnnouncements(classroomId: classroomId, cancellation: cancellation);
        if (_isRetryStale(section: section, c: cancellation, gen: gen, loadGen: loadGen, emit: emit, id: studentId)) {
          return;
        }
        final stampedAt = _clock();
        final resolved = _resolveList(res, previous, keepContent: previous.status.hasContent, stampedAt: stampedAt);
        final updated = state.copyWith(announcements: resolved);
        final rem = _firstEnabledFailure(updated);
        _emitParentHomeRetryResult(
          emit: emit,
          current: state,
          updated: updated,
          remainingFailure: rem,
          allHealthy: res.isSuccess && _hasAnyEnabledSection() && rem == null,
          stampedAt: stampedAt,
        );
    }
  }

  bool _isSectionModuleEnabled(ParentHomeSection section) => switch (section) {
    ParentHomeSection.attendance => _isModuleEnabled(TenantModules.attendance),
    ParentHomeSection.personalCare =>
      _isModuleEnabled(TenantModules.dailyCare) && _isModuleEnabled(TenantModules.students),
    ParentHomeSection.classCare || ParentHomeSection.care => _isModuleEnabled(TenantModules.dailyCare),
    ParentHomeSection.pickup => _isModuleEnabled(TenantModules.pickups),
    ParentHomeSection.menu => _isModuleEnabled(TenantModules.nutrition),
    ParentHomeSection.tuition => _isModuleEnabled(TenantModules.finance),
    ParentHomeSection.announcements => TenantModules.announcementsAnyOf.any(_isModuleEnabled),
  };

  ParentHomeState _withSectionFailure(ParentHomeSection section, Failure failure) => switch (section) {
    ParentHomeSection.attendance => state.copyWith(
      attendance: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.personalCare => state.copyWith(
      personalCare: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.classCare => state.copyWith(
      classCare: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.pickup => state.copyWith(
      todayPickup: HomeSectionState(status: LoadStatus.failure, failure: failure),
    ),
    ParentHomeSection.care => state.copyWith(
      personalCare: HomeSectionState(status: LoadStatus.failure, failure: failure),
      classCare: HomeSectionState(status: LoadStatus.failure, failure: failure),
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

  bool _hasAnyEnabledSection() =>
      _isModuleEnabled(TenantModules.attendance) ||
      _isModuleEnabled(TenantModules.dailyCare) ||
      _isModuleEnabled(TenantModules.pickups) ||
      _isModuleEnabled(TenantModules.nutrition) ||
      _isModuleEnabled(TenantModules.finance) ||
      TenantModules.announcementsAnyOf.any(_isModuleEnabled);

  Failure? _firstEnabledFailure(ParentHomeState s) {
    final canDailyCare = _isModuleEnabled(TenantModules.dailyCare);
    final failures = <Failure?>[
      if (_isModuleEnabled(TenantModules.attendance)) s.attendance.failure,
      if (canDailyCare && _isModuleEnabled(TenantModules.students)) s.personalCare.failure,
      if (canDailyCare) s.classCare.failure,
      if (_isModuleEnabled(TenantModules.pickups)) s.todayPickup.failure,
      if (_isModuleEnabled(TenantModules.nutrition)) s.menu.failure,
      if (_isModuleEnabled(TenantModules.finance)) s.tuition.failure,
      if (TenantModules.announcementsAnyOf.any(_isModuleEnabled)) s.announcements.failure,
    ];
    for (final f in failures) {
      if (f != null && f is! CancelledFailure) return f;
    }
    return null;
  }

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

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _cancelAllSections();
    return super.close();
  }
}

void _emitParentHomeRetryResult({
  required Emitter<ParentHomeState> emit,
  required ParentHomeState current,
  required ParentHomeState updated,
  required Failure? remainingFailure,
  required bool allHealthy,
  required DateTime stampedAt,
}) {
  emit(
    updated.copyWith(
      lastUpdated: allHealthy ? stampedAt : current.lastUpdated,
      refreshFailure: current.refreshFailure != null ? remainingFailure : null,
      clearRefreshFailure: allHealthy || remainingFailure == null,
    ),
  );
}
