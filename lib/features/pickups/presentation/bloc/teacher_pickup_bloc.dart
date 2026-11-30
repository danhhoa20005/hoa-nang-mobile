import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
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

  Future<void> _onClassChanged(TeacherPickupClassChanged event, Emitter<TeacherPickupState> emit) async {
    if (event.classroomId == state.classroomId && state.status.hasContent) return;
    emit(TeacherPickupState(classroomId: event.classroomId, status: LoadStatus.loading, filter: state.filter));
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
    final classroomId = state.classroomId!;
    final result = await _getRoster(classroomId: classroomId, pickupDate: _today(), cancellation: cancellation);
    // NOTE: bỏ response của lớp cũ khi giáo viên đã đổi lớp.
    if (cancellation.isCancelled || state.classroomId != classroomId) return;
    if (result.failureOrNull is CancelledFailure) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
          failure: () => failure,
        ),
      ),
      (roster) => emit(
        state.copyWith(
          status: roster.roster.isEmpty ? LoadStatus.empty : LoadStatus.success,
          classRoster: () => roster,
          failure: () => null,
          lastUpdated: _now(),
          needsVerificationReload: false,
        ),
      ),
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
    if (state.actionStatus == SubmitStatus.submitting) return;
    final req = event.request;
    // SECURITY: chặn ở cả tầng BLoC nếu chưa tích xác nhận đã đối chiếu danh tính.
    if (!req.identityVerified) {
      emit(
        state.copyWith(
          actionStatus: SubmitStatus.failure,
          actionFailure: () => const ValidationFailure(code: 'PICKUP_IDENTITY_REQUIRED'),
          needsVerificationReload: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
        actionMessage: () => null,
        pendingAbsentRequest: () => null,
        absentConflictMessage: () => null,
        needsVerificationReload: false,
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
          pickupDate: state.classRoster?.pickupDate.isNotEmpty == true ? state.classRoster!.pickupDate : _today(),
          pickerId: req.pickerId,
          pickerKey: req.pickerKey,
          note: req.confirmationNote,
          forceAbsentHandover: req.forceAbsentHandover,
        ),
      );
    }

    result.fold(
      (failure) {
        if (_requiresAbsentException(req, failure)) {
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.idle,
              pendingAbsentRequest: () => req,
              absentConflictMessage: () => failure.message,
              actionFailure: () => null,
            ),
          );
          return;
        }
        final unknownOutcome = failure is NetworkFailure || failure is TimeoutFailure;
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.failure,
            actionFailure: () => failure,
            needsVerificationReload: unknownOutcome,
          ),
        );
      },
      (message) {
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.success,
            actionMessage: () => message,
            needsVerificationReload: false,
          ),
        );
        // NOTE: chỉ đổi trạng thái trẻ bằng cách tải lại roster sau khi server OK.
        add(const TeacherPickupRefreshed());
      },
    );
  }

  bool _requiresAbsentException(TeacherHandoverRequest req, Failure failure) {
    if (failure is! ConflictFailure || req.forceAbsentHandover) return false;
    final target = state.findStudent(req.studentId);
    if (target != null && target.isAbsent) return true;
    final msg = (failure.message ?? '').toLowerCase();
    return msg.contains('vắng') || msg.contains('nghỉ có phép') || failure.code == 'ABSENT_HANDOVER';
  }

  Future<void> _onUndoRequested(TeacherPickupUndoRequested event, Emitter<TeacherPickupState> emit) async {
    if (state.actionStatus == SubmitStatus.submitting) return;
    emit(
      state.copyWith(
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
        actionMessage: () => null,
        needsVerificationReload: false,
      ),
    );
    final result = await _undoHandover(pickupId: event.pickupId, reason: event.reason);
    result.fold(
      (failure) {
        final unknownOutcome = failure is NetworkFailure || failure is TimeoutFailure;
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.failure,
            actionFailure: () => failure,
            needsVerificationReload: unknownOutcome,
          ),
        );
      },
      (message) {
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.success,
            actionMessage: () => message,
            needsVerificationReload: false,
          ),
        );
        add(const TeacherPickupRefreshed());
      },
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
