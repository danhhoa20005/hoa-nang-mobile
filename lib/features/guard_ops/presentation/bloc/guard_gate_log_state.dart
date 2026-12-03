part of 'guard_gate_log_bloc.dart';

/// Trạng thái của [GuardGateLogBloc] — G12 Nhật ký cổng chỉ đọc.
final class GuardGateLogState extends Equatable {
  const GuardGateLogState({
    this.status = LoadStatus.initial,
    this.dateKey = '',
    this.events = const [],
    this.filter = GuardGateLogFilter.all,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String dateKey;
  final List<GuardGateEvent> events;
  final GuardGateLogFilter filter;
  final Failure? failure;
  final DateTime? lastUpdated;

  int get arrivalCount => events.where((e) => e.isArrival).length;
  int get departureCount => events.where((e) => e.isDeparture).length;

  List<GuardGateEvent> get filteredEvents => switch (filter) {
    GuardGateLogFilter.all => events,
    GuardGateLogFilter.arrival => events.where((e) => e.isArrival).toList(growable: false),
    GuardGateLogFilter.departure => events.where((e) => e.isDeparture).toList(growable: false),
  };

  GuardGateLogState copyWith({
    LoadStatus? status,
    String? dateKey,
    List<GuardGateEvent>? events,
    GuardGateLogFilter? filter,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) => GuardGateLogState(
    status: status ?? this.status,
    dateKey: dateKey ?? this.dateKey,
    events: events ?? this.events,
    filter: filter ?? this.filter,
    failure: clearFailure ? null : (failure ?? this.failure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [status, dateKey, events, filter, failure, lastUpdated];
}
