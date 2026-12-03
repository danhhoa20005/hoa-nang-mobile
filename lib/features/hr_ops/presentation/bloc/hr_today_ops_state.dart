import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_drilldown_entities.dart';

/// Trạng thái ảnh chụp vận hành trong ngày của phòng Nhân sự (`HR01`).
class HrTodayOpsState extends Equatable {
  const HrTodayOpsState({
    this.status = LoadStatus.initial,
    this.submitStatus = SubmitStatus.idle,
    this.snapshot,
    this.failure,
    this.actionFailure,
    this.actionMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final SubmitStatus submitStatus;
  final HrTodayOpsSnapshot? snapshot;
  final Failure? failure;
  final Failure? actionFailure;
  final String? actionMessage;
  final DateTime? lastUpdated;

  HrTodayOpsState copyWith({
    LoadStatus? status,
    SubmitStatus? submitStatus,
    HrTodayOpsSnapshot? snapshot,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
    DateTime? lastUpdated,
  }) => HrTodayOpsState(
    status: status ?? this.status,
    submitStatus: submitStatus ?? this.submitStatus,
    snapshot: snapshot ?? this.snapshot,
    failure: clearFailure ? null : (failure ?? this.failure),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [status, submitStatus, snapshot, failure, actionFailure, actionMessage, lastUpdated];
}
