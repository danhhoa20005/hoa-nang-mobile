part of 'announcements_bloc.dart';

sealed class AnnouncementsEvent extends Equatable {
  const AnnouncementsEvent();

  @override
  List<Object?> get props => [];
}

final class AnnouncementsStarted extends AnnouncementsEvent {
  const AnnouncementsStarted({this.classroomId});

  final String? classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class AnnouncementsClassroomChanged extends AnnouncementsEvent {
  const AnnouncementsClassroomChanged(this.classroomId);

  final String? classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class AnnouncementsRefreshed extends AnnouncementsEvent {
  const AnnouncementsRefreshed();
}
