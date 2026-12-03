part of 'chef_kitchen_history_bloc.dart';

class ChefKitchenHistoryState extends Equatable {
  const ChefKitchenHistoryState({
    this.txStatus = LoadStatus.initial,
    this.transactions = const [],
    this.txTypeFilter,
    this.txStartDate,
    this.txEndDate,
    this.txFailure,
    this.inspectionsStatus = LoadStatus.initial,
    this.inspections = const [],
    this.inspectionsFailure,
    this.samplesStatus = LoadStatus.initial,
    this.samples = const [],
    this.samplesFailure,
    this.reconciliationStatus = LoadStatus.initial,
    this.reconciliationDateKey = '',
    this.reconciliation,
    this.reconciliationFailure,
  });

  final LoadStatus txStatus;
  final List<KitchenInventoryTransaction> transactions;
  final String? txTypeFilter;
  final String? txStartDate;
  final String? txEndDate;
  final Failure? txFailure;

  final LoadStatus inspectionsStatus;
  final List<KitchenFoodInspection> inspections;
  final Failure? inspectionsFailure;

  final LoadStatus samplesStatus;
  final List<KitchenFoodSample> samples;
  final Failure? samplesFailure;

  final LoadStatus reconciliationStatus;
  final String reconciliationDateKey;
  final KitchenReconciliationReport? reconciliation;
  final Failure? reconciliationFailure;

  ChefKitchenHistoryState copyWith({
    LoadStatus? txStatus,
    List<KitchenInventoryTransaction>? transactions,
    String? txTypeFilter,
    bool clearTxTypeFilter = false,
    String? txStartDate,
    bool clearTxStartDate = false,
    String? txEndDate,
    bool clearTxEndDate = false,
    Failure? txFailure,
    bool clearTxFailure = false,
    LoadStatus? inspectionsStatus,
    List<KitchenFoodInspection>? inspections,
    Failure? inspectionsFailure,
    bool clearInspectionsFailure = false,
    LoadStatus? samplesStatus,
    List<KitchenFoodSample>? samples,
    Failure? samplesFailure,
    bool clearSamplesFailure = false,
    LoadStatus? reconciliationStatus,
    String? reconciliationDateKey,
    KitchenReconciliationReport? reconciliation,
    bool clearReconciliation = false,
    Failure? reconciliationFailure,
    bool clearReconciliationFailure = false,
  }) => ChefKitchenHistoryState(
    txStatus: txStatus ?? this.txStatus,
    transactions: transactions ?? this.transactions,
    txTypeFilter: clearTxTypeFilter ? null : (txTypeFilter ?? this.txTypeFilter),
    txStartDate: clearTxStartDate ? null : (txStartDate ?? this.txStartDate),
    txEndDate: clearTxEndDate ? null : (txEndDate ?? this.txEndDate),
    txFailure: clearTxFailure ? null : (txFailure ?? this.txFailure),
    inspectionsStatus: inspectionsStatus ?? this.inspectionsStatus,
    inspections: inspections ?? this.inspections,
    inspectionsFailure: clearInspectionsFailure ? null : (inspectionsFailure ?? this.inspectionsFailure),
    samplesStatus: samplesStatus ?? this.samplesStatus,
    samples: samples ?? this.samples,
    samplesFailure: clearSamplesFailure ? null : (samplesFailure ?? this.samplesFailure),
    reconciliationStatus: reconciliationStatus ?? this.reconciliationStatus,
    reconciliationDateKey: reconciliationDateKey ?? this.reconciliationDateKey,
    reconciliation: clearReconciliation ? null : (reconciliation ?? this.reconciliation),
    reconciliationFailure: clearReconciliationFailure ? null : (reconciliationFailure ?? this.reconciliationFailure),
  );

  @override
  List<Object?> get props => [
    txStatus,
    transactions,
    txTypeFilter,
    txStartDate,
    txEndDate,
    txFailure,
    inspectionsStatus,
    inspections,
    inspectionsFailure,
    samplesStatus,
    samples,
    samplesFailure,
    reconciliationStatus,
    reconciliationDateKey,
    reconciliation,
    reconciliationFailure,
  ];
}
