import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/repositories/principal_ops_repository.dart';

/// Sự kiện màn hình Tổng quan Ban Giám hiệu (`/principal/home`).
sealed class PrincipalDashboardEvent extends Equatable {
  const PrincipalDashboardEvent();

  @override
  List<Object?> get props => [];
}

final class PrincipalDashboardLoaded extends PrincipalDashboardEvent {
  const PrincipalDashboardLoaded({this.month});

  final String? month;

  @override
  List<Object?> get props => [month];
}

final class PrincipalDashboardRefreshed extends PrincipalDashboardEvent {
  const PrincipalDashboardRefreshed();
}

final class EmergencyModeResolved extends PrincipalDashboardEvent {
  const EmergencyModeResolved({required this.id, required this.resolutionNote});

  final String id;
  final String resolutionNote;

  @override
  List<Object?> get props => [id, resolutionNote];
}

final class InternalDirectiveSent extends PrincipalDashboardEvent {
  const InternalDirectiveSent({
    required this.category,
    required this.priority,
    required this.title,
    required this.message,
    required this.roles,
    this.location = '',
    this.eventAt,
  });

  final String category;
  final String priority;
  final String title;
  final String message;
  final List<String> roles;
  final String location;
  final DateTime? eventAt;

  @override
  List<Object?> get props => [category, priority, title, message, roles, location, eventAt];
}

/// Trạng thái bảng điều khiển Tổng quan Ban Giám hiệu với lỗi từng nguồn trung thực (`PR01`).
class PrincipalDashboardState extends Equatable {
  const PrincipalDashboardState({
    this.status = LoadStatus.initial,
    this.month = '',
    this.summary,
    this.workCounts,
    this.alerts,
    this.activeEmergency,
    this.failure,
    this.summaryFailure,
    this.workFailure,
    this.alertsFailure,
    this.emergencyFailure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
    this.actionTick = 0,
  });

  final LoadStatus status;
  final String month;
  final ExecutiveSummary? summary;
  final PrincipalWorkCounts? workCounts;
  final PrincipalAlerts? alerts;
  final EmergencyModeInfo? activeEmergency;
  final Failure? failure;
  final Failure? summaryFailure;
  final Failure? workFailure;
  final Failure? alertsFailure;
  final Failure? emergencyFailure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? feedbackMessage;
  final int actionTick;

  PrincipalDashboardState copyWith({
    LoadStatus? status,
    String? month,
    ExecutiveSummary? summary,
    PrincipalWorkCounts? workCounts,
    PrincipalAlerts? alerts,
    EmergencyModeInfo? activeEmergency,
    bool clearEmergency = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? summaryFailure,
    bool clearSummaryFailure = false,
    Failure? workFailure,
    bool clearWorkFailure = false,
    Failure? alertsFailure,
    bool clearAlertsFailure = false,
    Failure? emergencyFailure,
    bool clearEmergencyFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    int? actionTick,
  }) => PrincipalDashboardState(
    status: status ?? this.status,
    month: month ?? this.month,
    summary: summary ?? this.summary,
    workCounts: workCounts ?? this.workCounts,
    alerts: alerts ?? this.alerts,
    activeEmergency: clearEmergency ? null : (activeEmergency ?? this.activeEmergency),
    failure: clearFailure ? null : (failure ?? this.failure),
    summaryFailure: clearSummaryFailure ? null : (summaryFailure ?? this.summaryFailure),
    workFailure: clearWorkFailure ? null : (workFailure ?? this.workFailure),
    alertsFailure: clearAlertsFailure ? null : (alertsFailure ?? this.alertsFailure),
    emergencyFailure: clearEmergencyFailure ? null : (emergencyFailure ?? this.emergencyFailure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: feedbackMessage ?? this.feedbackMessage,
    actionTick: actionTick ?? this.actionTick,
  );

  @override
  List<Object?> get props => [
    status,
    month,
    summary,
    workCounts,
    alerts,
    activeEmergency,
    failure,
    summaryFailure,
    workFailure,
    alertsFailure,
    emergencyFailure,
    lastUpdated,
    submitStatus,
    submitFailure,
    feedbackMessage,
    actionTick,
  ];
}

/// BLoC tải song song tổng quan điều hành, công việc chờ duyệt, cảnh báo ưu tiên và chế độ khẩn cấp.
class PrincipalDashboardBloc extends Bloc<PrincipalDashboardEvent, PrincipalDashboardState> {
  PrincipalDashboardBloc(this._repository) : super(const PrincipalDashboardState()) {
    on<PrincipalDashboardLoaded>(_onLoad, transformer: restartable());
    on<PrincipalDashboardRefreshed>(_onRefresh, transformer: restartable());
    on<EmergencyModeResolved>(_onResolveEmergency, transformer: droppable());
    on<InternalDirectiveSent>(_onSendDirective, transformer: droppable());
  }

  final PrincipalOpsRepository _repository;

  Future<void> _onLoad(PrincipalDashboardLoaded event, Emitter<PrincipalDashboardState> emit) async {
    final targetMonth = event.month ?? (state.month.isNotEmpty ? state.month : _currentMonth());
    emit(state.copyWith(status: LoadStatus.loading, month: targetMonth, clearFailure: true));
    await _fetchAll(targetMonth, emit);
  }

  Future<void> _onRefresh(PrincipalDashboardRefreshed event, Emitter<PrincipalDashboardState> emit) async {
    final targetMonth = state.month.isNotEmpty ? state.month : _currentMonth();
    emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _fetchAll(targetMonth, emit);
  }

  Future<void> _fetchAll(String month, Emitter<PrincipalDashboardState> emit) async {
    final results = await Future.wait<Object?>([
      _repository.getExecutiveSummary(month: month),
      _repository.getPrincipalWork(),
      _repository.getPrincipalAlerts(),
      _repository.getActiveEmergencyMode(),
    ]);
    if (emit.isDone) return;
    final summaryRes = results[0]! as Result<ExecutiveSummary>;
    final workRes = results[1]! as Result<PrincipalWorkCounts>;
    final alertsRes = results[2]! as Result<PrincipalAlerts>;
    final emergencyRes = results[3]! as Result<EmergencyModeInfo?>;

    if (!summaryRes.isSuccess && !workRes.isSuccess && !alertsRes.isSuccess) {
      final err = summaryRes.failureOrNull ?? workRes.failureOrNull ?? alertsRes.failureOrNull;
      emit(_applyPerCallFailures(state.copyWith(status: LoadStatus.failure, failure: err), results));
      return;
    }

    final emergency = emergencyRes.valueOrNull;
    final next = state.copyWith(
      status: LoadStatus.success,
      summary: summaryRes.valueOrNull ?? state.summary,
      workCounts: workRes.valueOrNull ?? state.workCounts,
      alerts: alertsRes.valueOrNull ?? state.alerts,
      activeEmergency: emergency,
      clearEmergency: emergencyRes.isSuccess && emergency == null,
      clearFailure: true,
      lastUpdated: DateTime.now(),
    );
    emit(_applyPerCallFailures(next, results));
  }

  PrincipalDashboardState _applyPerCallFailures(PrincipalDashboardState base, List<Object?> results) {
    final s = results[0]! as Result<ExecutiveSummary>;
    final w = results[1]! as Result<PrincipalWorkCounts>;
    final a = results[2]! as Result<PrincipalAlerts>;
    final e = results[3]! as Result<EmergencyModeInfo?>;
    return base.copyWith(
      summaryFailure: s.failureOrNull,
      clearSummaryFailure: s.isSuccess,
      workFailure: w.failureOrNull,
      clearWorkFailure: w.isSuccess,
      alertsFailure: a.failureOrNull,
      clearAlertsFailure: a.isSuccess,
      emergencyFailure: e.failureOrNull,
      clearEmergencyFailure: e.isSuccess,
    );
  }

  Future<void> _onResolveEmergency(EmergencyModeResolved event, Emitter<PrincipalDashboardState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await _repository.resolveEmergencyMode(id: event.id, resolutionNote: event.resolutionNote);
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.success,
            feedbackMessage: value,
            clearEmergency: true,
            actionTick: state.actionTick + 1,
          ),
        );
        await _fetchAll(state.month.isNotEmpty ? state.month : _currentMonth(), emit);
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<void> _onSendDirective(InternalDirectiveSent event, Emitter<PrincipalDashboardState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await _repository.sendInternalAnnouncement(
      category: event.category,
      priority: event.priority,
      title: event.title,
      message: event.message,
      roles: event.roles,
      location: event.location,
      eventAt: event.eventAt,
    );
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: value, actionTick: state.actionTick + 1),
        );
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  static String _currentMonth() {
    final now = SchoolTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }
}
