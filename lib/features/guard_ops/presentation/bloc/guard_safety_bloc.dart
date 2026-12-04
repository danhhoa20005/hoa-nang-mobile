import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_safety_event.dart';
part 'guard_safety_state.dart';

/// BLoC điều phối Tab 4 — **Sự cố an ninh, Bàn giao ca & Khẩn cấp** (`/guard/safety`).
///
/// SECURITY:
/// - Cập nhật sự cố chỉ nhận [GuardIncidentUpdateStatus] (`in_progress` / `handed_over`)
///   và tự chặn khi sự cố đã `handed_over` hoặc `closed` (`guardController.js:526-532`).
/// - Chỉ cho kích hoạt chế độ khẩn cấp; KHÔNG có event kết thúc chế độ khẩn cấp (`403` cho guard).
class GuardSafetyBloc extends Bloc<GuardSafetyEvent, GuardSafetyState> {
  GuardSafetyBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const GuardSafetyState()) {
    on<GuardSafetyLoaded>(_onLoaded, transformer: restartable());
    on<GuardSafetyRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardSafetySegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<GuardIncidentCreated>(_onCreateIncident, transformer: droppable());
    on<GuardIncidentStatusUpdated>(_onUpdateIncident, transformer: droppable());
    on<GuardHandoverCreated>(_onCreateHandover, transformer: droppable());
    on<GuardHandoverAccepted>(_onAcceptHandover, transformer: droppable());
    on<GuardEmergencyActivated>(_onActivateEmergency, transformer: droppable());
    on<GuardSafetyFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(GuardSafetyLoaded event, Emitter<GuardSafetyState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(state.copyWith(status: LoadStatus.loading, dateKey: targetDate, clearFailure: true));
    await _fetchAll(emit, targetDate);
  }

  Future<void> _onRefreshed(GuardSafetyRefreshed event, Emitter<GuardSafetyState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    if (state.status.hasContent) emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _fetchAll(emit, targetDate);
  }

  Future<void> _fetchAll(Emitter<GuardSafetyState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    _loadCancel?.cancel();
    final cancellation = _loadCancel = Cancellation();

    final emergencyFuture = _repo.getEmergencyMode(cancellation: cancellation);
    final incidentsFuture = _repo.getIncidents(cancellation: cancellation);
    final handoversFuture = _repo.getHandovers(dateKey: dateKey, cancellation: cancellation);
    final receiversFuture = _repo.getReceivers(cancellation: cancellation);

    final emergencyRes = await emergencyFuture;
    final incidentsRes = await incidentsFuture;
    final handoversRes = await handoversFuture;
    final receiversRes = await receiversFuture;
    if (emit.isDone || epoch != _loadEpoch) return;

    final incidents = incidentsRes.valueOrNull;
    final handovers = handoversRes.valueOrNull;
    if (incidents == null && handovers == null) {
      final failure =
          incidentsRes.failureOrNull ??
          handoversRes.failureOrNull ??
          const UnknownFailure(message: 'Không thể tải dữ liệu sự cố và bàn giao ca');
      if (failure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }

    final activeEmergency = emergencyRes.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        activeEmergency: activeEmergency != null && activeEmergency.isActive ? activeEmergency : null,
        clearEmergency: activeEmergency == null || !activeEmergency.isActive,
        incidents: incidents ?? state.incidents,
        handovers: handovers ?? state.handovers,
        receivers: receiversRes.valueOrNull ?? state.receivers,
        lastUpdated: _clock(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onCreateIncident(GuardIncidentCreated event, Emitter<GuardSafetyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.createIncident(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã ghi nhận sự cố an ninh và gửi cảnh báo phù hợp.',
        ),
      );
      await _fetchAll(emit, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onUpdateIncident(GuardIncidentStatusUpdated event, Emitter<GuardSafetyState> emit) async {
    if (event.currentStatus == 'handed_over' || event.currentStatus == 'closed') {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ConflictFailure(message: 'Sự cố đã bàn giao quản lý hoặc đã đóng, không thể chỉnh sửa.'),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.updateIncidentStatus(
      incidentId: event.incidentId,
      status: event.nextStatus,
      resolutionNote: event.resolutionNote,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã cập nhật sự cố sang trạng thái "${event.nextStatus.label}".',
        ),
      );
      await _fetchAll(emit, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCreateHandover(GuardHandoverCreated event, Emitter<GuardSafetyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.createHandover(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: 'Đã lưu biên bản bàn giao ca trực.'));
      await _fetchAll(emit, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onAcceptHandover(GuardHandoverAccepted event, Emitter<GuardSafetyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.acceptHandover(handoverId: event.handoverId, acceptanceNote: event.acceptanceNote);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: 'Đã xác nhận tiếp nhận ca trực.'));
      await _fetchAll(emit, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onActivateEmergency(GuardEmergencyActivated event, Emitter<GuardSafetyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.activateEmergencyMode(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (
      emergency,
    ) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          activeEmergency: emergency,
          feedbackMessage: 'Đã kích hoạt chế độ khẩn cấp toàn trường.',
        ),
      );
      await _fetchAll(emit, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
