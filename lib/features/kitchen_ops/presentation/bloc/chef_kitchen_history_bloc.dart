import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../../domain/repositories/kitchen_ops_repository.dart';

part 'chef_kitchen_history_event.dart';
part 'chef_kitchen_history_state.dart';

/// BLoC chỉ đọc điều phối màn **Lịch sử bếp (`CH11`)**:
/// - Lịch sử xuất/nhập kho theo loại & khoảng ngày (`GET /nutrition/inventory/transactions`)
/// - Lịch sử sổ kiểm thực 3 bước (`GET /nutrition/food-inspections`, chỉ đọc)
/// - Lịch sử sổ lưu mẫu 24h (`GET /nutrition/food-samples`)
/// - Tra cứu đối soát suất ăn theo ngày (`GET /nutrition/servings/reconciliation`)
class ChefKitchenHistoryBloc extends Bloc<ChefKitchenHistoryEvent, ChefKitchenHistoryState> {
  ChefKitchenHistoryBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ChefKitchenHistoryState()) {
    on<ChefKitchenHistoryTransactionsLoaded>(_onTransactionsLoaded, transformer: restartable());
    on<ChefKitchenHistoryInspectionsLoaded>(_onInspectionsLoaded, transformer: restartable());
    on<ChefKitchenHistorySamplesLoaded>(_onSamplesLoaded, transformer: restartable());
    on<ChefKitchenHistoryReconciliationLoaded>(_onReconciliationLoaded, transformer: restartable());
  }

  final KitchenOpsRepository _repo;
  final DateTime Function() _clock;
  Cancellation? _txCancel;
  Cancellation? _inspectionsCancel;
  Cancellation? _samplesCancel;
  Cancellation? _reconciliationCancel;

  @override
  Future<void> close() {
    _txCancel?.cancel();
    _inspectionsCancel?.cancel();
    _samplesCancel?.cancel();
    _reconciliationCancel?.cancel();
    return super.close();
  }

  Future<void> _onTransactionsLoaded(
    ChefKitchenHistoryTransactionsLoaded event,
    Emitter<ChefKitchenHistoryState> emit,
  ) async {
    emit(
      state.copyWith(
        txStatus: LoadStatus.loading,
        txTypeFilter: event.type,
        clearTxTypeFilter: event.type == null || event.type!.isEmpty,
        txStartDate: event.startDate,
        clearTxStartDate: event.startDate == null || event.startDate!.isEmpty,
        txEndDate: event.endDate,
        clearTxEndDate: event.endDate == null || event.endDate!.isEmpty,
        clearTxFailure: true,
      ),
    );
    _txCancel?.cancel();
    final cancellation = _txCancel = Cancellation();
    final res = await _repo.getInventoryTransactions(
      type: event.type,
      startDate: event.startDate,
      endDate: event.endDate,
      cancellation: cancellation,
    );
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(txStatus: LoadStatus.failure, txFailure: f));
      },
      (items) => emit(
        state.copyWith(
          txStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          transactions: List.unmodifiable(items),
          clearTxFailure: true,
        ),
      ),
    );
  }

  Future<void> _onInspectionsLoaded(
    ChefKitchenHistoryInspectionsLoaded event,
    Emitter<ChefKitchenHistoryState> emit,
  ) async {
    emit(state.copyWith(inspectionsStatus: LoadStatus.loading, clearInspectionsFailure: true));
    _inspectionsCancel?.cancel();
    final cancellation = _inspectionsCancel = Cancellation();
    final res = await _repo.getFoodInspections(cancellation: cancellation);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(inspectionsStatus: LoadStatus.failure, inspectionsFailure: f));
      },
      (items) => emit(
        state.copyWith(
          inspectionsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          inspections: List.unmodifiable(items),
          clearInspectionsFailure: true,
        ),
      ),
    );
  }

  Future<void> _onSamplesLoaded(ChefKitchenHistorySamplesLoaded event, Emitter<ChefKitchenHistoryState> emit) async {
    emit(state.copyWith(samplesStatus: LoadStatus.loading, clearSamplesFailure: true));
    _samplesCancel?.cancel();
    final cancellation = _samplesCancel = Cancellation();
    final res = await _repo.getFoodSamples(cancellation: cancellation);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(samplesStatus: LoadStatus.failure, samplesFailure: f));
      },
      (items) => emit(
        state.copyWith(
          samplesStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          samples: List.unmodifiable(items),
          clearSamplesFailure: true,
        ),
      ),
    );
  }

  Future<void> _onReconciliationLoaded(
    ChefKitchenHistoryReconciliationLoaded event,
    Emitter<ChefKitchenHistoryState> emit,
  ) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(
        reconciliationStatus: LoadStatus.loading,
        reconciliationDateKey: targetDate,
        clearReconciliationFailure: true,
      ),
    );
    _reconciliationCancel?.cancel();
    final cancellation = _reconciliationCancel = Cancellation();
    final res = await _repo.getReconciliation(dateKey: targetDate, cancellation: cancellation);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(reconciliationStatus: LoadStatus.failure, reconciliationFailure: f));
      },
      (report) => emit(
        state.copyWith(
          reconciliationStatus: report.rows.isEmpty ? LoadStatus.empty : LoadStatus.success,
          reconciliationDateKey: targetDate,
          reconciliation: report,
          clearReconciliationFailure: true,
        ),
      ),
    );
  }
}
