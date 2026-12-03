part of 'guard_quick_search_bloc.dart';

/// Sự kiện của [GuardQuickSearchBloc] — G10 Tra cứu nhanh toàn trường.
sealed class GuardQuickSearchEvent extends Equatable {
  const GuardQuickSearchEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardQuickSearchStarted extends GuardQuickSearchEvent {
  const GuardQuickSearchStarted({this.initialQuery = ''});

  final String initialQuery;

  @override
  List<Object?> get props => [initialQuery];
}

final class GuardQuickSearchQueryChanged extends GuardQuickSearchEvent {
  const GuardQuickSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class GuardQuickSearchNextPageRequested extends GuardQuickSearchEvent {
  const GuardQuickSearchNextPageRequested();
}

final class GuardQuickSearchArrivalRecorded extends GuardQuickSearchEvent {
  const GuardQuickSearchArrivalRecorded({required this.studentId, required this.studentName});

  final String studentId;
  final String studentName;

  @override
  List<Object?> get props => [studentId, studentName];
}
