part of 'guard_gate_log_bloc.dart';

/// Bộ lọc loại sự kiện trong G12 Nhật ký cổng.
enum GuardGateLogFilter { all, arrival, departure }

/// Sự kiện của [GuardGateLogBloc] (chỉ đọc).
sealed class GuardGateLogEvent extends Equatable {
  const GuardGateLogEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardGateLogLoaded extends GuardGateLogEvent {
  const GuardGateLogLoaded({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class GuardGateLogRefreshed extends GuardGateLogEvent {
  const GuardGateLogRefreshed();
}

final class GuardGateLogFilterChanged extends GuardGateLogEvent {
  const GuardGateLogFilterChanged(this.filter);

  final GuardGateLogFilter filter;

  @override
  List<Object?> get props => [filter];
}
