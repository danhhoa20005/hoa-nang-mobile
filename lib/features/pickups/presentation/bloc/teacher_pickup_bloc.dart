import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/usecases/pickup_usecases.dart';

part 'teacher_pickup_event.dart';
part 'teacher_pickup_state.dart';

/// Màn bàn giao trả trẻ của giáo viên (`/teacher/pickups`).
///
/// SECURITY: TUYỆT ĐỐI KHÔNG optimistic update! Danh sách trẻ chỉ đổi sau khi
/// server trả OK và BLoC tải lại roster mới nhất. Lỗi 409 trẻ đang điểm danh
/// vắng yêu cầu giáo viên xác nhận ngoại lệ tường minh trước khi gửi lại với
/// `forceAbsentHandover: true`.
class TeacherPickupBloc extends Bloc<TeacherPickupEvent, TeacherPickupState> {
  TeacherPickupBloc({
    required GetPickupClassRoster getRoster,
    required ConfirmPickup confirmPickup,
    required DirectHandover directHandover,
    required UndoHandover undoHandover,
    String Function()? today,
    DateTime Function()? now,
  }) : _getRoster = getRoster,
       _confirmPickup = confirmPickup,
       _directHandover = directHandover,
       _undoHandover = undoHandover,
       _today = today ?? SchoolTime.todayKey,
       _now = now ?? DateTime.now,
       super(const TeacherPickupState()) {
    on<TeacherPickupClassChanged>(_onClassChanged, transformer: restartable());
    on<TeacherPickupDateChanged>(_onDateChanged, transformer: restartable());
    on<TeacherPickupRefreshed>(_onRefreshed, transformer: restartable());
    on<TeacherPickupFilterChanged>(_onFilterChanged);
    on<TeacherPickupSearchChanged>(_onSearchChanged);
    on<TeacherPickupHandoverSubmitted>(_onHandoverSubmitted, transformer: droppable());
    on<TeacherPickupAbsentConfirmationDismissed>(_onAbsentConfirmationDismissed);
    on<TeacherPickupUndoRequested>(_onUndoRequested, transformer: droppable());
  }

  final GetPickupClassRoster _getRoster;
  final ConfirmPickup _confirmPickup;
  final DirectHandover _directHandover;
  final UndoHandover _undoHandover;
  final String Function() _today;
  final DateTime Function() _now;
  Cancellation? _cancellation;
  int _generation = 0;
  int _loadGeneration = 0;

  Future<void> _onClassChanged(TeacherPickupClassChanged event, Emitter<TeacherPickupState> emit) async {
    if (event.classroomId == state.classroomId && state.status.hasContent) return;
    _generation++;
    _cancellation?.cancel();
    emit(
      TeacherPickupState(
        classroomId: event.classroomId,
        selectedDate: state.selectedDate,
        status: LoadStatus.loading,
        filter: state.filter,
      ),
    );
    await _load(emit);
  }

  Future<void> _onDateChanged(TeacherPickupDateChanged event, Emitter<TeacherPickupState> emit) async {
    final nextDate = event.dateKey.trim();
    if (nextDate.isEmpty) return;
    final today = _today();
    final alreadyLoadedForDate =
        nextDate == state.effectiveDateKey(today) &&
        state.classRoster != null &&
        !state.isStaleRosterDate(today) &&
        !state.needsVerificationReload &&
        state.status != LoadStatus.initial;
    if (alreadyLoadedForDate) return;
    final currentTargetDate = state.selectedDate.isNotEmpty ? state.selectedDate : today;
    _generation++;
    _cancellation?.cancel();
    emit(
      state.copyWith(
        selectedDate: nextDate,
        status: LoadStatus.loading,
        classRoster: () => null,
        failure: () => null,
        pendingAbsentRequest: () => null,
        absentConflictMessage: () => null,
        needsVerificationReload: nextDate == currentTargetDate ? state.needsVerificationReload : false,
        conflictReloaded: false,
      ),
    );
    await _load(emit);
  }

  Future<void> _onRefreshed(TeacherPickupRefreshed event, Emitter<TeacherPickupState> emit) async {
    if (state.classroomId == null) return;
    emit(state.copyWith(status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading));
    await _load(emit);
  }

  Future<void> _load(Emitter<TeacherPickupState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final classroomId = state.classroomId;
    if (classroomId == null) return;
    final scopeGen = _generation;
    final loadGen = ++_loadGeneration;
    final targetDate = state.selectedDate.isNotEmpty ? state.selectedDate : _today();
    final result = await _getRoster(classroomId: classroomId, pickupDate: targetDate, cancellation: cancellation);
    // NOTE: bỏ response cũ khi giáo viên đã đổi lớp/ngày, có request mới hơn hoặc BLoC đã đóng.
    final scopeChanged = state.classroomId != classroomId || _generation != scopeGen || _loadGeneration != loadGen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;
    if (result.failureOrNull is CancelledFailure) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
          failure: () => failure,
        ),
      ),
      (roster) {
        if (roster.classroomId != classroomId || roster.pickupDate != targetDate) {
          emit(
            state.copyWith(
              status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
              failure: () => const MalformedResponseFailure(message: 'Pickup roster scope mismatch'),
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: roster.roster.isEmpty ? LoadStatus.empty : LoadStatus.success,
            classRoster: () => roster,
            failure: () => null,
            lastUpdated: _now(),
            needsVerificationReload: false,
          ),
        );
      },
    );
  }

  void _onFilterChanged(TeacherPickupFilterChanged event, Emitter<TeacherPickupState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onSearchChanged(TeacherPickupSearchChanged event, Emitter<TeacherPickupState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onAbsentConfirmationDismissed(
    TeacherPickupAbsentConfirmationDismissed event,
    Emitter<TeacherPickupState> emit,
  ) {
    emit(state.copyWith(pendingAbsentRequest: () => null, absentConflictMessage: () => null));
  }

  Future<void> _onHandoverSubmitted(TeacherPickupHandoverSubmitted event, Emitter<TeacherPickupState> emit) async {
    if (!state.canMutate(_today())) return;
    final req = event.request;
    // SECURITY: chặn ở cả tầng BLoC nếu chưa tích xác nhận đã đối chiếu danh tính.
    if (!req.identityVerified) {
      emit(
        state.copyWith(
          actionStatus: SubmitStatus.failure,
          actionFailure: () => const ValidationFailure(code: 'PICKUP_IDENTITY_REQUIRED'),
          conflictReloaded: false,
        ),
      );
      return;
    }

    final classroomId = state.classroomId;
    final scopeGen = _generation;
    final pickupDate = state.classRoster?.pickupDate.isNotEmpty == true ? state.classRoster!.pickupDate : _today();

    emit(
      state.copyWith(
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
        actionMessage: () => null,
        pendingAbsentRequest: () => null,
        absentConflictMessage: () => null,
        conflictReloaded: false,
      ),
    );

    final Result<String?> result;
    if (req.scheduledPickupId != null && req.scheduledPickupId!.isNotEmpty) {
      result = await _confirmPickup(
        ConfirmPickupParams(
          pickupId: req.scheduledPickupId!,
          confirmationNote: req.confirmationNote,
          photoCompared: req.photoCompared,
          vehicleCompared: req.vehicleCompared,
          forceAbsentHandover: req.forceAbsentHandover,
        ),
      );
    } else {
      result = await _directHandover(
        DirectHandoverParams(
          studentId: req.studentId,
          pickupDate: pickupDate,
          pickerId: req.pickerId,
          pickerKey: req.pickerKey,
          note: req.confirmationNote,
          forceAbsentHandover: req.forceAbsentHandover,
        ),
      );
    }

    final scopeChanged = state.classroomId != classroomId || _generation != scopeGen;
    if (emit.isDone || isClosed || scopeChanged) return;

    result.fold(
      (failure) {
        if (_requiresAbsentException(req, failure)) {
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.idle,
              pendingAbsentRequest: () => req,
              absentConflictMessage: () => AppLocale.serverMessageOr(failure.message, ''),
              actionFailure: () => null,
              conflictReloaded: false,
            ),
          );
          return;
        }
        final isConflict = failure is ConflictFailure;
        final unknownOutcome =
            failure is NetworkFailure || failure is TimeoutFailure || failure is MalformedResponseFailure;
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.failure,
            actionFailure: () => failure,
            needsVerificationReload: state.needsVerificationReload || unknownOutcome,
            conflictReloaded: isConflict,
          ),
        );
        // SAFETY: xung đột trạng thái (vd: đã bàn giao trên thiết bị khác) → tự tải lại roster chuẩn từ server.
        if (isConflict && !isClosed) add(const TeacherPickupRefreshed());
      },
      (message) {
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.success,
            actionMessage: () => message,
            needsVerificationReload: false,
            conflictReloaded: false,
          ),
        );
        // NOTE: chỉ đổi trạng thái trẻ bằng cách tải lại roster sau khi server OK.
        if (!isClosed) add(const TeacherPickupRefreshed());
      },
    );
  }

  /// Chỉ phân loại 409 là ngoại lệ trẻ vắng khi mã/thông điệp từ server thực sự
  /// đề cập tới trạng thái điểm danh vắng (không dựa vào trạng thái local để
  /// tránh che giấu xung đột đã bàn giao trên thiết bị khác).
  bool _requiresAbsentException(TeacherHandoverRequest req, Failure failure) {
    if (failure is! ConflictFailure || req.forceAbsentHandover) return false;
    final code = (failure.code ?? '').toUpperCase();
    if (code == 'ABSENT_HANDOVER' || code.contains('ABSENT')) return true;
    final msg = (failure.message ?? '').toLowerCase();
    return msg.contains('vắng') || msg.contains('nghỉ có phép') || msg.contains('absent') || msg.contains('điểm danh');
  }

  Future<void> _onUndoRequested(TeacherPickupUndoRequested event, Emitter<TeacherPickupState> emit) async {
    if (!state.canMutate(_today())) return;
    final classroomId = state.classroomId;
    final scopeGen = _generation;

    emit(
      state.copyWith(
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
        actionMessage: () => null,
        conflictReloaded: false,
      ),
    );
    final result = await _undoHandover(pickupId: event.pickupId, reason: event.reason);
    final scopeChanged = state.classroomId != classroomId || _generation != scopeGen;
    if (emit.isDone || isClosed || scopeChanged) return;

    result.fold(
      (failure) {
        final isConflict = failure is ConflictFailure;
        final unknownOutcome =
            failure is NetworkFailure || failure is TimeoutFailure || failure is MalformedResponseFailure;
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.failure,
            actionFailure: () => failure,
            needsVerificationReload: state.needsVerificationReload || unknownOutcome,
            conflictReloaded: isConflict,
          ),
        );
        if (isConflict && !isClosed) add(const TeacherPickupRefreshed());
      },
      (message) {
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.success,
            actionMessage: () => message,
            needsVerificationReload: false,
            conflictReloaded: false,
          ),
        );
        if (!isClosed) add(const TeacherPickupRefreshed());
      },
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _loadGeneration++;
    _cancellation?.cancel();
    return super.close();
  }
}
