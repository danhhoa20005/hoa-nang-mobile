part of 'announcement_form_bloc.dart';

final class AnnouncementFormState extends Equatable {
  const AnnouncementFormState({this.status = SubmitStatus.idle, this.created, this.failure});

  final SubmitStatus status;
  final Announcement? created;
  final Failure? failure;

  AnnouncementFormState copyWith({
    SubmitStatus? status,
    Announcement? created,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AnnouncementFormState(
      status: status ?? this.status,
      created: created ?? this.created,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, created, failure];
}
