part of 'guard_dashboard_bloc.dart';

/// Sự kiện của [GuardDashboardBloc] (Tab 1 — Trực cổng hôm nay / Nhân viên hỗ trợ).
sealed class GuardDashboardEvent extends Equatable {
  const GuardDashboardEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardDashboardLoaded extends GuardDashboardEvent {
  const GuardDashboardLoaded({this.dateKey, this.supportStaffOnly = false});

  final String? dateKey;
  final bool supportStaffOnly;

  @override
  List<Object?> get props => [dateKey, supportStaffOnly];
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

final class GuardDashboardFeedbackCleared extends GuardDashboardEvent {
  const GuardDashboardFeedbackCleared();
}
