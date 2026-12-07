import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../domain/entities/care_entities.dart';
import '../../domain/usecases/daily_care_usecases.dart';

part 'parent_care_event.dart';
part 'parent_care_state.dart';

/// Sổ bé của phụ huynh: gộp sổ lớp + nhật ký riêng của con đang chọn (`P-04`).
///
/// NOTE:
/// - Mặc định lọc `Hôm nay` (`SchoolTime.todayKey`) khi mở lần đầu; bảo toàn `filterDateKey`
///   hợp lệ (hoặc chế độ Lịch sử `null`) khi phụ huynh chuyển đổi qua lại giữa các con.
/// - Nguồn nhật ký riêng (`/students/:id/daily-reports`) tuân thủ cổng `TenantModules.students`.
/// - Chỉ tăng `lastUpdated` khi tất cả các nguồn được bật đều tải thành công (`PT-04`).
class ParentCareBloc extends Bloc<ParentCareEvent, ParentCareState> {
  ParentCareBloc({
    required GetClassCareReports getClassReports,
    required GetStudentDailyReports getDailyReports,
    DateTime Function()? now,
    bool Function(String module)? isModuleEnabled,
  }) : _getClassReports = getClassReports,
       _getDailyReports = getDailyReports,
       _now = now ?? DateTime.now,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       super(const ParentCareState()) {
    on<ParentCareStudentChanged>(_onStudentChanged, transformer: restartable());
    on<ParentCareRefreshed>(_onRefreshed, transformer: restartable());
    on<ParentCareFilterChanged>(_onFilterChanged);
  }

  static bool _allEnabled(String _) => true;

  final GetClassCareReports _getClassReports;
  final GetStudentDailyReports _getDailyReports;
  final DateTime Function() _now;
  final bool Function(String module) _isModuleEnabled;
  bool? _studentsModuleOverride;
  Cancellation? _cancellation;
  int _generation = 0;

  String get _todayKey => SchoolTime.todayKey(_now());

  bool get _canReadPersonal => (_studentsModuleOverride ?? true) && _isModuleEnabled(TenantModules.students);

  String? _normalizeOrDefaultFilter(String? rawKey, {required bool preserveNull}) {
    if (rawKey == null) return preserveNull ? null : _todayKey;
    final parsed = SchoolTime.parseDateKey(rawKey);
    return parsed == null ? _todayKey : SchoolTime.dateKey(parsed);
  }

  Future<void> _onStudentChanged(ParentCareStudentChanged event, Emitter<ParentCareState> emit) async {
    if (event.studentsModuleEnabled != null) {
      _studentsModuleOverride = event.studentsModuleEnabled;
    }
    final hasExplicitInitialDate = event.initialDateKey != null;
    if (event.studentId == state.studentId &&
        event.classroomId == state.classroomId &&
        state.status.hasContent &&
        !event.force) {
      if (hasExplicitInitialDate) {
        final target = _normalizeOrDefaultFilter(event.initialDateKey, preserveNull: false);
        emit(state.copyWith(filterDateKey: () => target, filterInitialized: true));
      }
      return;
    }
    final preservedFilter = hasExplicitInitialDate
        ? _normalizeOrDefaultFilter(event.initialDateKey, preserveNull: false)
        : state.filterInitialized
        ? _normalizeOrDefaultFilter(state.filterDateKey, preserveNull: true)
        : _todayKey;

    _generation++;
    _cancellation?.cancel();
    emit(
      ParentCareState(
        studentId: event.studentId,
        classroomId: event.classroomId,
        status: LoadStatus.loading,
        filterDateKey: preservedFilter,
        filterInitialized: true,
      ),
    );
    await _load(emit);
  }

  Future<void> _onRefreshed(ParentCareRefreshed event, Emitter<ParentCareState> emit) async {
    if (state.studentId == null) return;
    emit(state.copyWith(status: state.hasLoadedOnce ? LoadStatus.refreshing : LoadStatus.loading));
    await _load(emit);
  }

  void _onFilterChanged(ParentCareFilterChanged event, Emitter<ParentCareState> emit) {
    final normalized = _normalizeOrDefaultFilter(event.dateKey, preserveNull: true);
    emit(state.copyWith(filterDateKey: () => normalized, filterInitialized: true));
  }

  Future<void> _load(Emitter<ParentCareState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final studentId = state.studentId;
    if (studentId == null) return;
    final classroomId = state.classroomId;
    final gen = ++_generation;

    final classEnabled = classroomId != null && classroomId.isNotEmpty;
    final personalEnabled = _canReadPersonal;

    final classFuture = classEnabled ? _getClassReports(classroomId, cancellation: cancellation) : null;
    final dailyFuture = personalEnabled ? _getDailyReports(studentId, cancellation: cancellation) : null;

    final classResult = classFuture == null ? null : await classFuture;
    final dailyResult = dailyFuture == null ? null : await dailyFuture;

    // NOTE: response của trẻ cũ (đã đổi con), request cũ hoặc khi BLoC đóng thì bỏ qua.
    final scopeChanged = state.studentId != studentId || state.classroomId != classroomId || _generation != gen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;

    final classFailure = classResult?.failureOrNull;
    final dailyFailure = dailyResult?.failureOrNull;
    if (classFailure is CancelledFailure || dailyFailure is CancelledFailure) return;

    final classReports = classResult == null
        ? const <ClassCareReport>[]
        : classResult.valueOrNull ?? state.classReports;
    final personal = dailyResult == null
        ? const <StudentDailyReport>[]
        : dailyResult.valueOrNull ?? state.personalReports;

    final hasEnabledSource = classEnabled || personalEnabled;
    final bothSucceeded = hasEnabledSource && classFailure == null && dailyFailure == null;

    final next = state.copyWith(
      classReports: classReports,
      personalReports: personal,
      classFailure: () => classFailure,
      personalFailure: () => dailyFailure,
      lastUpdated: bothSucceeded ? _now() : state.lastUpdated,
      hasLoadedOnce: true,
    );
    final allFailed =
        hasEnabledSource && (!classEnabled || classFailure != null) && (!personalEnabled || dailyFailure != null);
    emit(next.copyWith(status: _resolveStatus(next, allFailed)));
  }

  LoadStatus _resolveStatus(ParentCareState s, bool allFailed) {
    if (allFailed && s.classReports.isEmpty && s.personalReports.isEmpty) return LoadStatus.failure;
    if (s.timeline.isEmpty && s.classFailure == null && s.personalFailure == null) return LoadStatus.empty;
    return LoadStatus.success;
  }

  @override
  Future<void> close() {
    _generation++;
    _cancellation?.cancel();
    return super.close();
  }
}
