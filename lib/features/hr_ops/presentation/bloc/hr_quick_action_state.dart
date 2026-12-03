import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';

/// Trạng thái hỗ trợ cho các sheet drill-down độc lập (`HR03` lịch sử & `HR07`/`HR09` điều động thay thế).
class HrQuickActionState extends Equatable {
  const HrQuickActionState({
    this.profileStatus = LoadStatus.initial,
    this.employee,
    this.history = const [],
    this.replacementDataStatus = LoadStatus.initial,
    this.staffingOverview,
    this.activeEmployees = const [],
    this.submitStatus = SubmitStatus.idle,
    this.failure,
    this.actionMessage,
    this.actionFailure,
  });

  final LoadStatus profileStatus;
  final HrEmployee? employee;
  final List<EmployeeHistoryEntry> history;
  final LoadStatus replacementDataStatus;
  final StaffingOverview? staffingOverview;
  final List<HrEmployee> activeEmployees;
  final SubmitStatus submitStatus;
  final Failure? failure;
  final String? actionMessage;
  final Failure? actionFailure;

  HrQuickActionState copyWith({
    LoadStatus? profileStatus,
    HrEmployee? employee,
    List<EmployeeHistoryEntry>? history,
    LoadStatus? replacementDataStatus,
    StaffingOverview? staffingOverview,
    List<HrEmployee>? activeEmployees,
    SubmitStatus? submitStatus,
    Failure? failure,
    bool clearFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) => HrQuickActionState(
    profileStatus: profileStatus ?? this.profileStatus,
    employee: employee ?? this.employee,
    history: history ?? this.history,
    replacementDataStatus: replacementDataStatus ?? this.replacementDataStatus,
    staffingOverview: staffingOverview ?? this.staffingOverview,
    activeEmployees: activeEmployees ?? this.activeEmployees,
    submitStatus: submitStatus ?? this.submitStatus,
    failure: clearFailure ? null : (failure ?? this.failure),
    actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
  );

  @override
  List<Object?> get props => [
    profileStatus,
    employee,
    history,
    replacementDataStatus,
    staffingOverview,
    activeEmployees,
    submitStatus,
    failure,
    actionMessage,
    actionFailure,
  ];
}
