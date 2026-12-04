import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';
import '../../domain/repositories/principal_ops_repository.dart';

/// Sự kiện trong sheet chi tiết sự cố an ninh (`PR07`).
sealed class PrincipalIncidentDetailEvent extends Equatable {
  const PrincipalIncidentDetailEvent();

  @override
  List<Object?> get props => [];
}

final class IncidentInstructionAdded extends PrincipalIncidentDetailEvent {
  const IncidentInstructionAdded(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

final class IncidentDetailAcknowledged extends PrincipalIncidentDetailEvent {
  const IncidentDetailAcknowledged();
}

final class IncidentDetailClosed extends PrincipalIncidentDetailEvent {
  const IncidentDetailClosed(this.resolutionNote);

  final String resolutionNote;

  @override
  List<Object?> get props => [resolutionNote];
}

/// Trạng thái xử lý sự cố an ninh chi tiết (`PR07`), không optimistic update.
final class PrincipalIncidentDetailState extends Equatable {
  const PrincipalIncidentDetailState({
    required this.incident,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
    this.actionTick = 0,
    this.didMutate = false,
  });

  final SecurityIncidentItem incident;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? feedbackMessage;
  final int actionTick;
  final bool didMutate;

  PrincipalIncidentDetailState copyWith({
    SecurityIncidentItem? incident,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    int? actionTick,
    bool? didMutate,
  }) => PrincipalIncidentDetailState(
    incident: incident ?? this.incident,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: feedbackMessage ?? this.feedbackMessage,
    actionTick: actionTick ?? this.actionTick,
    didMutate: didMutate ?? this.didMutate,
  );

  @override
  List<Object?> get props => [incident, submitStatus, submitFailure, feedbackMessage, actionTick, didMutate];
}

/// BLoC xử lý ghi chỉ đạo quản lý, tiếp nhận và đóng sự cố an ninh (`PR07`).
class PrincipalIncidentDetailBloc extends Bloc<PrincipalIncidentDetailEvent, PrincipalIncidentDetailState> {
  PrincipalIncidentDetailBloc({
    required SecurityIncidentItem initialIncident,
    required PrincipalOpsRepository opsRepository,
    required PrincipalDrilldownRepository drilldownRepository,
  }) : _opsRepo = opsRepository,
       _drilldownRepo = drilldownRepository,
       super(PrincipalIncidentDetailState(incident: initialIncident)) {
    on<IncidentInstructionAdded>(_onAddInstruction, transformer: sequential());
    on<IncidentDetailAcknowledged>(_onAcknowledge, transformer: sequential());
    on<IncidentDetailClosed>(_onClose, transformer: sequential());
  }

  final PrincipalOpsRepository _opsRepo;
  final PrincipalDrilldownRepository _drilldownRepo;

  Future<void> _onAddInstruction(IncidentInstructionAdded e, Emitter<PrincipalIncidentDetailState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await _drilldownRepo.addIncidentInstruction(id: state.incident.id, note: e.note);
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(
            incident: value,
            submitStatus: SubmitStatus.success,
            feedbackMessage: PureL10n.pPrinMsgIncidentInstructionAdded(),
            actionTick: state.actionTick + 1,
            didMutate: true,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<void> _onAcknowledge(IncidentDetailAcknowledged e, Emitter<PrincipalIncidentDetailState> emit) async {
    await _runOpsAction(() => _opsRepo.acknowledgeIncident(state.incident.id), emit);
  }

  Future<void> _onClose(IncidentDetailClosed e, Emitter<PrincipalIncidentDetailState> emit) async {
    await _runOpsAction(() => _opsRepo.closeIncident(id: state.incident.id, resolutionNote: e.resolutionNote), emit);
  }

  Future<void> _runOpsAction(
    Future<Result<String>> Function() action,
    Emitter<PrincipalIncidentDetailState> emit,
  ) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await action();
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        final refreshed = await _findLatestIncident();
        if (emit.isDone) return;
        emit(
          state.copyWith(
            incident: refreshed ?? state.incident,
            submitStatus: SubmitStatus.success,
            feedbackMessage: value,
            actionTick: state.actionTick + 1,
            didMutate: true,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<SecurityIncidentItem?> _findLatestIncident() async {
    final listRes = await _opsRepo.getSecurityIncidents();
    final items = listRes.valueOrNull;
    if (items == null) return null;
    for (final item in items) {
      if (item.id == state.incident.id) return item;
    }
    return null;
  }
}
