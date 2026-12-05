import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/announcements_usecases.dart';

part 'announcement_form_event.dart';
part 'announcement_form_state.dart';

/// Gửi thông báo lớp mới tới toàn bộ phụ huynh trong lớp đang chọn (chỉ giáo viên).
class AnnouncementFormBloc extends Bloc<AnnouncementFormEvent, AnnouncementFormState> {
  AnnouncementFormBloc(this._createAnnouncement) : super(const AnnouncementFormState()) {
    // SECURITY: droppable ngăn gửi trùng thông báo tới toàn bộ phụ huynh lớp.
    on<AnnouncementSubmitted>(_onSubmitted, transformer: droppable());
    on<AnnouncementFormUnknownCleared>(_onUnknownCleared);
  }

  final CreateAnnouncement _createAnnouncement;

  void _onUnknownCleared(AnnouncementFormUnknownCleared event, Emitter<AnnouncementFormState> emit) {
    emit(state.copyWith(status: SubmitStatus.idle, clearFailure: true));
  }

  Future<void> _onSubmitted(AnnouncementSubmitted event, Emitter<AnnouncementFormState> emit) async {
    if (state.status == SubmitStatus.submitting || state.status == SubmitStatus.success) return;
    emit(state.copyWith(status: SubmitStatus.submitting, clearFailure: true));
    if (event.classroomId.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SubmitStatus.failure,
          failure: const ValidationFailure(code: 'CLASSROOM_REQUIRED'),
        ),
      );
      return;
    }
    if (!AnnouncementRules.isValidTitle(event.title)) {
      emit(
        state.copyWith(
          status: SubmitStatus.failure,
          failure: const ValidationFailure(code: 'TITLE_INVALID'),
        ),
      );
      return;
    }
    if (!AnnouncementRules.isValidContent(event.content)) {
      emit(
        state.copyWith(
          status: SubmitStatus.failure,
          failure: const ValidationFailure(code: 'CONTENT_INVALID'),
        ),
      );
      return;
    }

    final result = await _createAnnouncement(
      classroomId: event.classroomId,
      title: event.title,
      content: event.content,
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(status: SubmitStatus.failure, failure: failure)),
      (created) => emit(state.copyWith(status: SubmitStatus.success, created: created, clearFailure: true)),
    );
  }
}
