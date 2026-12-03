part of 'guard_logs_bloc.dart';

/// Phân đoạn của Tab 3 — Khách ra vào & Giao nhận hàng NCC.
enum GuardLogsSegment { visitors, deliveries }

/// Sự kiện của [GuardLogsBloc].
sealed class GuardLogsEvent extends Equatable {
  const GuardLogsEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardLogsLoaded extends GuardLogsEvent {
  const GuardLogsLoaded({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class GuardLogsRefreshed extends GuardLogsEvent {
  const GuardLogsRefreshed();
}

final class GuardLogsSegmentChanged extends GuardLogsEvent {
  const GuardLogsSegmentChanged(this.segment);

  final GuardLogsSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class GuardVisitorCreated extends GuardLogsEvent {
  const GuardVisitorCreated(this.params);

  final CreateGuardVisitorParams params;

  @override
  List<Object?> get props => [params];
}

final class GuardVisitorCheckedOut extends GuardLogsEvent {
  const GuardVisitorCheckedOut(this.visitorId);

  final String visitorId;

  @override
  List<Object?> get props => [visitorId];
}

final class GuardDeliveryCreated extends GuardLogsEvent {
  const GuardDeliveryCreated(this.params);

  final CreateGuardDeliveryParams params;

  @override
  List<Object?> get props => [params];
}

final class GuardDeliveryCheckedOut extends GuardLogsEvent {
  const GuardDeliveryCheckedOut(this.deliveryId);

  final String deliveryId;

  @override
  List<Object?> get props => [deliveryId];
}

final class GuardLogsFeedbackCleared extends GuardLogsEvent {
  const GuardLogsFeedbackCleared();
}
