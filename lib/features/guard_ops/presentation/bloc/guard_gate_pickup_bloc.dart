import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_gate_pickup_event.dart';
part 'guard_gate_pickup_handlers.dart';
part 'guard_gate_pickup_state.dart';

/// BLoC điều phối Tab 2 — **Cổng đón trẻ, QR & OTP** (`/guard/gate`).
///
/// SECURITY:
/// - Ghi nhận qua cổng (`/guard/gate-events`) CHỈ gọi `recordStudentArrival` (`direction: 'arrival'`).
/// - Cả `confirmPickup` và `directHandover` đều kiểm tra bắt buộc `identityVerified`,
///   `photoCompared` (khi có ảnh) và `vehicleCompared` (khi có biển số) trước khi gọi API.
/// - Không bao giờ cập nhật lạc quan khi bàn giao trẻ — chờ server xác nhận rồi tải lại roster.
class GuardGatePickupBloc extends Bloc<GuardGatePickupEvent, GuardGatePickupState> {
  GuardGatePickupBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const GuardGatePickupState()) {
    on<GuardGateStarted>(_onStarted, transformer: restartable());
    on<GuardGateRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardGateSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<GuardGateClassroomSelected>(_onClassroomSelected, transformer: restartable());
    on<GuardGateStudentSearchChanged>(_onSearchChanged, transformer: restartable());
    on<GuardGateArrivalRecorded>(_onArrivalRecorded, transformer: droppable());
    on<GuardGatePickupConfirmed>(_handlePickupConfirmed, transformer: droppable());
    on<GuardGateDirectHandoverSubmitted>(_handleDirectHandover, transformer: droppable());
    on<GuardGateUndoHandoverSubmitted>(_handleUndoHandover, transformer: droppable());
    on<GuardGateQrResolved>(_handleQrResolved, transformer: droppable());
    on<GuardGateQrCleared>((_, emit) => emit(state.copyWith(clearQrResult: true)));
    on<GuardGateOtpRequested>(_handleOtpRequested, transformer: droppable());
    on<GuardGateOtpVerified>(_handleOtpVerified, transformer: droppable());
    on<GuardGateOtpReset>((_, emit) => emit(state.copyWith(clearOtpChallenge: true, clearVerifiedOtpPickup: true)));
    on<GuardGateFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  static const int _studentsPageSize = 10;

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;
  Cancellation? _rosterCancel;
  Cancellation? _searchCancel;

  Cancellation _resetLoadCancel() {
    _loadCancel?.cancel();
    _rosterCancel?.cancel();
    return _loadCancel = Cancellation();
  }

  Cancellation _resetRosterCancel() {
    _rosterCancel?.cancel();
    return _rosterCancel = Cancellation();
  }

  Cancellation _resetSearchCancel() {
    _searchCancel?.cancel();
    return _searchCancel = Cancellation();
  }

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _rosterCancel?.cancel();
    _searchCancel?.cancel();
    return super.close();
  }

  String _effectiveDateKey() => state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());

  Future<void> _onStarted(GuardGateStarted event, Emitter<GuardGatePickupState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(state.copyWith(status: LoadStatus.loading, dateKey: targetDate, clearFailure: true));
    await _loadInitial(emit, targetDate);
  }

  Future<void> _onRefreshed(GuardGateRefreshed event, Emitter<GuardGatePickupState> emit) async {
    final targetDate = _effectiveDateKey();
    if (state.status.hasContent) emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _loadInitial(emit, targetDate);
  }

  Future<void> _loadInitial(Emitter<GuardGatePickupState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    final cancellation = _resetLoadCancel();
    final (classroomsRes, gateEventsRes, studentsRes) = await (
      _repo.getPickupClassrooms(cancellation: cancellation),
      _repo.getGateEvents(dateKey: dateKey, cancellation: cancellation),
      _repo.searchGuardStudents(search: state.searchQuery, cancellation: cancellation),
    ).wait;
    if (emit.isDone || epoch != _loadEpoch) return;

    final classrooms = classroomsRes.valueOrNull;
    if (classrooms == null) {
      final failure = classroomsRes.failureOrNull ?? const UnknownFailure(message: 'Không thể tải danh sách lớp');
      if (failure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }

    final selectedId = classrooms.any((c) => c.id == state.selectedClassroomId)
        ? state.selectedClassroomId
        : (classrooms.isNotEmpty ? classrooms.first.id : '');

    GuardPickupRoster? roster;
    List<GuardPickupRecord> pickups = const [];
    if (selectedId.isNotEmpty) {
      final (rosterRes, pickupsRes) = await (
        _repo.getPickupRoster(classroomId: selectedId, pickupDate: dateKey, cancellation: cancellation),
        _repo.getScheduledPickups(pickupDate: dateKey, classroomId: selectedId, cancellation: cancellation),
      ).wait;
      if (emit.isDone || epoch != _loadEpoch) return;
      roster = rosterRes.valueOrNull;
      pickups = pickupsRes.valueOrNull ?? const [];
    }

    final initialStudents = studentsRes.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        classrooms: classrooms,
        selectedClassroomId: selectedId,
        roster: roster,
        clearRoster: roster == null,
        rosterLoading: false,
        scheduledPickups: pickups,
        students: initialStudents ?? state.students,
        studentsPage: 1,
        studentsHasMore: initialStudents != null ? initialStudents.length >= _studentsPageSize : state.studentsHasMore,
        studentsLoadingMore: false,
        gateEvents: gateEventsRes.valueOrNull ?? state.gateEvents,
        lastUpdated: _clock(),
        clearFailure: true,
        clearUnknownOutcome: true,
      ),
    );
  }

  Future<void> _onClassroomSelected(GuardGateClassroomSelected event, Emitter<GuardGatePickupState> emit) async {
    final dateKey = _effectiveDateKey();
    emit(state.copyWith(selectedClassroomId: event.classroomId, rosterLoading: true));
    await _reloadRosterAndPickups(emit, event.classroomId, dateKey);
  }

  Future<void> _reloadRosterAndPickups(Emitter<GuardGatePickupState> emit, String classroomId, String dateKey) async {
    if (classroomId.isEmpty) return;
    final cancellation = _resetRosterCancel();
    final (rosterRes, pickupsRes) = await (
      _repo.getPickupRoster(classroomId: classroomId, pickupDate: dateKey, cancellation: cancellation),
      _repo.getScheduledPickups(pickupDate: dateKey, classroomId: classroomId, cancellation: cancellation),
    ).wait;
    if (emit.isDone) return;
    if (rosterRes.failureOrNull is CancelledFailure && pickupsRes.failureOrNull is CancelledFailure) return;
    emit(
      state.copyWith(
        roster: rosterRes.valueOrNull ?? state.roster,
        scheduledPickups: pickupsRes.valueOrNull ?? state.scheduledPickups,
        rosterLoading: false,
        lastUpdated: _clock(),
      ),
    );
  }

  Future<void> _onSearchChanged(GuardGateStudentSearchChanged event, Emitter<GuardGatePickupState> emit) async {
    if (event.loadMore) {
      await _loadMoreStudents(emit);
      return;
    }
    final cancellation = _resetSearchCancel();
    emit(state.copyWith(searchQuery: event.query, studentsLoading: true, studentsPage: 1, studentsLoadingMore: false));
    final res = await _repo.searchGuardStudents(search: event.query, page: 1, cancellation: cancellation);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(studentsLoading: false));
      },
      (items) => emit(
        state.copyWith(
          students: List.unmodifiable(items),
          studentsPage: 1,
          studentsHasMore: items.length >= _studentsPageSize,
          studentsLoading: false,
        ),
      ),
    );
  }

  Future<void> _loadMoreStudents(Emitter<GuardGatePickupState> emit) async {
    if (!state.studentsHasMore || state.studentsLoadingMore) return;
    final nextPage = state.studentsPage + 1;
    final cancellation = _resetSearchCancel();
    emit(state.copyWith(studentsLoadingMore: true));
    final res = await _repo.searchGuardStudents(search: state.searchQuery, page: nextPage, cancellation: cancellation);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(studentsLoadingMore: false));
      },
      (nextItems) {
        final seen = <String>{for (final s in state.students) s.id};
        final merged = [...state.students, ...nextItems.where((s) => seen.add(s.id))];
        emit(
          state.copyWith(
            students: List.unmodifiable(merged),
            studentsPage: nextPage,
            studentsHasMore: nextItems.length >= _studentsPageSize,
            studentsLoadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onArrivalRecorded(GuardGateArrivalRecorded event, Emitter<GuardGatePickupState> emit) async {
    final dateKey = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.recordStudentArrival(studentId: event.studentId, method: event.method, note: event.note);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f, 'ghi nhận bé ${event.studentName} đến cổng'), (_) async {
      final gateEventsRes = await _repo.getGateEvents(dateKey: dateKey);
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã ghi nhận bé ${event.studentName} đến cổng trường.',
          gateEvents: gateEventsRes.valueOrNull ?? state.gateEvents,
          clearQrResult: true,
          clearUnknownOutcome: true,
        ),
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  /// Ghi nhận lỗi thao tác ghi và bật trạng thái `unknownOutcome` khi gặp timeout/mất mạng.
  void _emitWriteFailure(Emitter<GuardGatePickupState> emit, Failure failure, String actionLabel) {
    final isUnknown = failure is TimeoutFailure || failure is NetworkFailure;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: failure,
        unknownOutcome: isUnknown ? true : state.unknownOutcome,
        unknownOutcomeMessage: isUnknown
            ? 'Chưa rõ kết quả $actionLabel do mất kết nối hoặc quá thời gian chờ. '
                  'Hãy tải lại trạng thái từ máy chủ trước khi thao tác lại để tránh ghi trùng.'
            : state.unknownOutcomeMessage,
      ),
    );
  }
}
