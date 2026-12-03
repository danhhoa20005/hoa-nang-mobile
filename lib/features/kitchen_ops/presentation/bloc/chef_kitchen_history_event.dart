part of 'chef_kitchen_history_bloc.dart';

sealed class ChefKitchenHistoryEvent extends Equatable {
  const ChefKitchenHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class ChefKitchenHistoryTransactionsLoaded extends ChefKitchenHistoryEvent {
  const ChefKitchenHistoryTransactionsLoaded({this.type, this.startDate, this.endDate});

  final String? type;
  final String? startDate;
  final String? endDate;

  @override
  List<Object?> get props => [type, startDate, endDate];
}

final class ChefKitchenHistoryInspectionsLoaded extends ChefKitchenHistoryEvent {
  const ChefKitchenHistoryInspectionsLoaded();
}

final class ChefKitchenHistorySamplesLoaded extends ChefKitchenHistoryEvent {
  const ChefKitchenHistorySamplesLoaded();
}

final class ChefKitchenHistoryReconciliationLoaded extends ChefKitchenHistoryEvent {
  const ChefKitchenHistoryReconciliationLoaded({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}
