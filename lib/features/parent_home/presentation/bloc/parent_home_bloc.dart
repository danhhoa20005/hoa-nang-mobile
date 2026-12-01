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
import '../../domain/usecases/parent_home_usecases.dart';

part 'parent_home_event.dart';
part 'parent_home_state.dart';

/// Điều phối tải độc lập các section trang chủ phụ huynh theo bé đang chọn.
///
/// NOTE: `ParentHomeStarted`, `ParentHomeChildChanged` và `ParentHomeRefreshed`
/// dùng chung bucket `restartable()` kèm [Cancellation] để đổi con hủy toàn bộ
/// request đang chạy và không bao giờ hiển thị dữ liệu của bé cũ.
class ParentHomeBloc extends Bloc<ParentHomeEvent, ParentHomeState> {
  ParentHomeBloc({
    required GetUnreadNotifications getUnreadNotifications,
    required GetTodayAttendance getTodayAttendance,
    required GetTodayCareReport getTodayCareReport,
    required GetTodayMenu getTodayMenu,
    required GetTuitionDue getTuitionDue,
    required GetRecentAnnouncements getRecentAnnouncements,
    DateTime Function()? clock,
    bool Function(String module)? isModuleEnabled,
  }) : _getUnread = getUnreadNotifications,
       _getAttendance = getTodayAttendance,
       _getCare = getTodayCareReport,
       _getMenu = getTodayMenu,
       _getTuition = getTuitionDue,
       _getAnnouncements = getRecentAnnouncements,
       _clock = clock ?? DateTime.now,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       super(const ParentHomeState()) {
    on<ParentHomeLoadEvent>(_onLoad, transformer: restartable());
    on<ParentHomeSectionRetried>(_onRetrySection, transformer: concurrent());
  }

  static bool _allEnabled(String _) => true;
  static const _moduleDisabled = ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN');

  final GetUnreadNotifications _getUnread;
  final GetTodayAttendance _getAttendance;
  final GetTodayCareReport _getCare;
  final GetTodayMenu _getMenu;
  final GetTuitionDue _getTuition;
  final GetRecentAnnouncements _getAnnouncements;
  final DateTime Function() _clock;
  final bool Function(String module) _isModuleEnabled;

  Cancellation? _cancellation;

  Future<void> _onLoad(ParentHomeLoadEvent event, Emitter<ParentHomeState> emit) async {
    final (studentId, classroomId, isRefresh) = switch (event) {
      ParentHomeStarted(:final studentId, :final classroomId) => (studentId, classroomId, false),
      ParentHomeChildChanged(:final studentId, :final classroomId) => (studentId, classroomId, false),
      ParentHomeRefreshed() => (state.studentId, state.classroomId, true),
    };
    if (studentId == null || studentId.isEmpty) return;

    _cancellation?.cancel();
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
          ? _getUnread(cancellation: cancellation)
          : Future<Result<int>>.value(const Result.success(0)),
      _isModuleEnabled(TenantModules.attendance)
          ? _getAttendance(studentId: studentId, todayKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayAttendance?>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.dailyCare)
          ? _getCare(studentId: studentId, classroomId: classroomId, todayKey: todayKey, cancellation: cancellation)
          : Future<Result<TodayCareSummary?>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.nutrition)
          ? _getMenu(classroomId: classroomId, today: today, cancellation: cancellation)
          : Future<Result<TodayMenuSummary?>>.value(const Result.failure(_moduleDisabled)),
      _isModuleEnabled(TenantModules.finance)
          ? _getTuition(studentId: studentId, cancellation: cancellation)
          : Future<Result<TuitionDueSummary>>.value(const Result.failure(_moduleDisabled)),
      TenantModules.announcementsAnyOf.any(_isModuleEnabled)
          ? _getAnnouncements(classroomId: classroomId, cancellation: cancellation)
          : Future<Result<List<HomeAnnouncementItem>>>.value(const Result.failure(_moduleDisabled)),
    ).wait;

    if (emit.isDone || cancellation.isCancelled) return;

    final nextAttendance = _resolveNullable(attendanceRes, previous.attendance, keepContent: keepContent);
    final nextCare = _resolveNullable(careRes, previous.care, keepContent: keepContent);
    final nextMenu = _resolveNullable(menuRes, previous.menu, keepContent: keepContent);
    final nextTuition = _resolveTuition(tuitionRes, previous.tuition, keepContent: keepContent);
    final nextAnnouncements = _resolveList(announcementsRes, previous.announcements, keepContent: keepContent);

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
        lastUpdated: anySucceeded ? _clock() : previous.lastUpdated,
      ),
    );
  }

  Future<void> _onRetrySection(ParentHomeSectionRetried event, Emitter<ParentHomeState> emit) async {
    final studentId = state.studentId;
    final classroomId = state.classroomId;
    if (studentId == null || studentId.isEmpty) return;
    final cancellation = _cancellation ?? Cancellation();
    final now = _clock();
    final today = SchoolTime.toSchool(now);
    final todayKey = SchoolTime.dateKey(today);

    switch (event.section) {
      case ParentHomeSection.attendance:
        emit(state.copyWith(attendance: const HomeSectionState(status: LoadStatus.loading)));
        final res = await _getAttendance(studentId: studentId, todayKey: todayKey, cancellation: cancellation);
        if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;
        emit(state.copyWith(attendance: _resolveNullable(res, state.attendance, keepContent: false)));
      case ParentHomeSection.care:
        emit(state.copyWith(care: const HomeSectionState(status: LoadStatus.loading)));
        final res = await _getCare(
          studentId: studentId,
          classroomId: classroomId,
          todayKey: todayKey,
          cancellation: cancellation,
        );
        if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;
        emit(state.copyWith(care: _resolveNullable(res, state.care, keepContent: false)));
      case ParentHomeSection.menu:
        emit(state.copyWith(menu: const HomeSectionState(status: LoadStatus.loading)));
        final res = await _getMenu(classroomId: classroomId, today: today, cancellation: cancellation);
        if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;
        emit(state.copyWith(menu: _resolveNullable(res, state.menu, keepContent: false)));
      case ParentHomeSection.tuition:
        emit(state.copyWith(tuition: const HomeSectionState(status: LoadStatus.loading)));
        final res = await _getTuition(studentId: studentId, cancellation: cancellation);
        if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;
        emit(state.copyWith(tuition: _resolveTuition(res, state.tuition, keepContent: false)));
      case ParentHomeSection.announcements:
        emit(state.copyWith(announcements: const HomeSectionState(status: LoadStatus.loading)));
        final res = await _getAnnouncements(classroomId: classroomId, cancellation: cancellation);
        if (emit.isDone || cancellation.isCancelled || state.studentId != studentId) return;
        emit(state.copyWith(announcements: _resolveList(res, state.announcements, keepContent: false)));
    }
  }

  HomeSectionState<T> _resolveNullable<T>(
    Result<T?> result,
    HomeSectionState<T> previous, {
    required bool keepContent,
  }) {
    return result.fold(
      (failure) => failure is CancelledFailure ? previous : previous.onFailure(failure, keepContent: keepContent),
      (value) => value == null
          ? HomeSectionState<T>(status: LoadStatus.empty)
          : HomeSectionState<T>(status: LoadStatus.success, data: value),
    );
  }

  HomeSectionState<TuitionDueSummary> _resolveTuition(
    Result<TuitionDueSummary> result,
    HomeSectionState<TuitionDueSummary> previous, {
    required bool keepContent,
  }) {
    return result.fold(
      (failure) => failure is CancelledFailure ? previous : previous.onFailure(failure, keepContent: keepContent),
      (value) => value.totalInvoices == 0
          ? const HomeSectionState<TuitionDueSummary>(status: LoadStatus.empty)
          : HomeSectionState<TuitionDueSummary>(status: LoadStatus.success, data: value),
    );
  }

  HomeSectionState<List<HomeAnnouncementItem>> _resolveList(
    Result<List<HomeAnnouncementItem>> result,
    HomeSectionState<List<HomeAnnouncementItem>> previous, {
    required bool keepContent,
  }) {
    return result.fold(
      (failure) => failure is CancelledFailure ? previous : previous.onFailure(failure, keepContent: keepContent),
      (value) => value.isEmpty
          ? const HomeSectionState<List<HomeAnnouncementItem>>(status: LoadStatus.empty)
          : HomeSectionState<List<HomeAnnouncementItem>>(status: LoadStatus.success, data: value),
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
    return super.close();
  }
}
