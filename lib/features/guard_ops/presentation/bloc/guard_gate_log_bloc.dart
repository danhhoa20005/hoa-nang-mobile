import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_gate_log_event.dart';
part 'guard_gate_log_state.dart';

/// BLoC chỉ đọc cho **G12 — Nhật ký cổng** (`GET /guard/gate-events?date=...`).
///
/// SECURITY: Tuyệt đối chỉ đọc — không cung cấp thao tác xóa, sửa hay ghi chiều ra cổng.
class GuardGateLogBloc extends Bloc<GuardGateLogEvent, GuardGateLogState> {
  GuardGateLogBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const GuardGateLogState()) {
    on<GuardGateLogLoaded>(_onLoaded, transformer: restartable());
    on<GuardGateLogRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardGateLogFilterChanged>((e, emit) => emit(state.copyWith(filter: e.filter)));
  }

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(GuardGateLogLoaded event, Emitter<GuardGateLogState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(state.copyWith(status: LoadStatus.loading, dateKey: targetDate, clearFailure: true));
    await _fetchEvents(emit, targetDate);
  }

  Future<void> _onRefreshed(GuardGateLogRefreshed event, Emitter<GuardGateLogState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _fetchEvents(emit, targetDate);
  }

  Future<void> _fetchEvents(Emitter<GuardGateLogState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    _loadCancel?.cancel();
    final cancellation = _loadCancel = Cancellation();
    final res = await _repo.getGateEvents(dateKey: dateKey, cancellation: cancellation);
    if (emit.isDone || epoch != _loadEpoch) return;

    res.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, dateKey: dateKey, failure: failure));
      },
      (events) => emit(
        state.copyWith(
          status: LoadStatus.success,
          dateKey: dateKey,
          events: List.unmodifiable(events),
          lastUpdated: _clock(),
          clearFailure: true,
        ),
      ),
    );
  }
}
