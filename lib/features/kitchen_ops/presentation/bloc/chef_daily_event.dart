part of 'chef_daily_bloc.dart';

sealed class ChefDailyEvent extends Equatable {
  const ChefDailyEvent();

  @override
  List<Object?> get props => [];
}

final class ChefDailyLoaded extends ChefDailyEvent {
  const ChefDailyLoaded({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class ChefDailyRefreshed extends ChefDailyEvent {
  const ChefDailyRefreshed();
}

final class ChefDailyAllergiesRetried extends ChefDailyEvent {
  const ChefDailyAllergiesRetried();
}

final class ChefDailyCookedRecorded extends ChefDailyEvent {
  const ChefDailyCookedRecorded({required this.classroomId, required this.count, this.note = ''});

  final String classroomId;
  final int count;
  final String note;

  @override
  List<Object?> get props => [classroomId, count, note];
}

final class ChefDailyDeliveredRecorded extends ChefDailyEvent {
  const ChefDailyDeliveredRecorded({required this.classroomId, required this.count, this.note = ''});

  final String classroomId;
  final int count;
  final String note;

  @override
  List<Object?> get props => [classroomId, count, note];
}

final class ChefDailyReconciliationClosed extends ChefDailyEvent {
  const ChefDailyReconciliationClosed({
    required this.leftoverCookedCount,
    required this.disposedCookedCount,
    this.note = '',
  });

  final int leftoverCookedCount;
  final int disposedCookedCount;
  final String note;

  @override
  List<Object?> get props => [leftoverCookedCount, disposedCookedCount, note];
}

final class ChefDailyFeedbackCleared extends ChefDailyEvent {
  const ChefDailyFeedbackCleared();
}
