part of 'announcements_bloc.dart';

final class AnnouncementsState extends Equatable {
  const AnnouncementsState({
    this.status = LoadStatus.initial,
    this.classroomId,
    this.items = const [],
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? classroomId;
  final List<Announcement> items;
  final Failure? failure;
  final DateTime? lastUpdated;

  ScopeKey get scope => ScopeKey([classroomId]);

  AnnouncementsState copyWith({
    LoadStatus? status,
    String? classroomId,
    bool clearClassroomId = false,
    List<Announcement>? items,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return AnnouncementsState(
      status: status ?? this.status,
      classroomId: clearClassroomId ? null : (classroomId ?? this.classroomId),
      items: items ?? this.items,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, classroomId, items, failure, lastUpdated];
}
