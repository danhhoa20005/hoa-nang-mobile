import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';

/// Sự kiện tải lịch sử quyết định phê duyệt chỉ đọc (`PR12`).
sealed class PrincipalDecisionHistoryEvent extends Equatable {
  const PrincipalDecisionHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class DecisionHistoryLoaded extends PrincipalDecisionHistoryEvent {
  const DecisionHistoryLoaded({this.limit = 50});

  final int limit;

  @override
  List<Object?> get props => [limit];
}

final class DecisionHistoryRefreshed extends PrincipalDecisionHistoryEvent {
  const DecisionHistoryRefreshed({this.limit = 50});

  final int limit;

  @override
  List<Object?> get props => [limit];
}

/// Trạng thái lịch sử quyết định phê duyệt chỉ đọc (`PR12`).
final class PrincipalDecisionHistoryState extends Equatable {
  const PrincipalDecisionHistoryState({
    this.status = LoadStatus.initial,
    this.records = const [],
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final List<PrincipalDecisionRecord> records;
  final Failure? failure;
  final DateTime? lastUpdated;

  PrincipalDecisionHistoryState copyWith({
    LoadStatus? status,
    List<PrincipalDecisionRecord>? records,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) => PrincipalDecisionHistoryState(
    status: status ?? this.status,
    records: records ?? this.records,
    failure: clearFailure ? null : (failure ?? this.failure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [status, records, failure, lastUpdated];
}

/// BLoC tải danh sách lịch sử quyết định chỉ đọc (`GET /reports/principal-decisions`).
class PrincipalDecisionHistoryBloc extends Bloc<PrincipalDecisionHistoryEvent, PrincipalDecisionHistoryState> {
  PrincipalDecisionHistoryBloc(this._repo) : super(const PrincipalDecisionHistoryState()) {
    on<DecisionHistoryLoaded>(_onLoad, transformer: restartable());
    on<DecisionHistoryRefreshed>(_onRefresh, transformer: restartable());
  }

  final PrincipalDrilldownRepository _repo;
  int _loadGen = 0;

  Future<void> _onLoad(DecisionHistoryLoaded e, Emitter<PrincipalDecisionHistoryState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true));
    await _fetch(e.limit, emit);
  }

  Future<void> _onRefresh(DecisionHistoryRefreshed e, Emitter<PrincipalDecisionHistoryState> emit) async {
    emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _fetch(e.limit, emit);
  }

  Future<void> _fetch(int limit, Emitter<PrincipalDecisionHistoryState> emit) async {
    final gen = ++_loadGen;
    final res = await _repo.getPrincipalDecisions(limit: limit);
    if (emit.isDone || gen != _loadGen) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (rows) => emit(
        state.copyWith(
          status: rows.isEmpty ? LoadStatus.empty : LoadStatus.success,
          records: List.unmodifiable(rows),
          clearFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }
}
