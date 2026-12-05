part of 'announcement_form_bloc.dart';

sealed class AnnouncementFormEvent extends Equatable {
  const AnnouncementFormEvent();

  @override
  List<Object?> get props => [];
}

final class AnnouncementSubmitted extends AnnouncementFormEvent {
  const AnnouncementSubmitted({required this.classroomId, required this.title, required this.content});

  final String classroomId;
  final String title;
  final String content;

  @override
  List<Object?> get props => [classroomId, title, content];
}

final class AnnouncementFormUnknownCleared extends AnnouncementFormEvent {
  const AnnouncementFormUnknownCleared();
}
