part of 'guard_dashboard_bloc.dart';

/// Sự kiện của [GuardDashboardBloc] (Tab 1 — Trực cổng hôm nay / Nhân viên hỗ trợ).
sealed class GuardDashboardEvent extends Equatable {
  const GuardDashboardEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardDashboardLoaded extends GuardDashboardEvent {
  const GuardDashboardLoaded({this.dateKey, this.supportStaffOnly = false, this.guardModuleEnabled = true});

  final String? dateKey;
  final bool supportStaffOnly;
  final bool guardModuleEnabled;

  @override
  List<Object?> get props => [dateKey, supportStaffOnly, guardModuleEnabled];
}

final class GuardDashboardRefreshed extends GuardDashboardEvent {
  const GuardDashboardRefreshed();
}

final class GuardDashboardVisitorCheckedOut extends GuardDashboardEvent {
  const GuardDashboardVisitorCheckedOut(this.visitorId);

  final String visitorId;

  @override
  List<Object?> get props => [visitorId];
}

final class GuardDashboardIncidentCreated extends GuardDashboardEvent {
  const GuardDashboardIncidentCreated(this.params);

  final CreateGuardIncidentParams params;

  @override
  List<Object?> get props => [params];
}

/// Cập nhật trạng thái sự cố ngay từ G01/G08 — CHỈ nhận `in_progress` hoặc `handed_over`.
final class GuardDashboardIncidentStatusUpdated extends GuardDashboardEvent {
  const GuardDashboardIncidentStatusUpdated({
    required this.incidentId,
    required this.currentStatus,
    required this.nextStatus,
    this.resolutionNote = '',
  });

  final String incidentId;
  final String currentStatus;
  final GuardIncidentUpdateStatus nextStatus;
  final String resolutionNote;

  @override
  List<Object?> get props => [incidentId, currentStatus, nextStatus, resolutionNote];
}

final class GuardDashboardFeedbackCleared extends GuardDashboardEvent {
  const GuardDashboardFeedbackCleared();
}
