import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

part 'chat_contacts_event.dart';
part 'chat_contacts_state.dart';

/// Danh bạ nhắn tin + mở/tạo hội thoại với một liên hệ.
class ChatContactsBloc extends Bloc<ChatContactsEvent, ChatContactsState> {
  ChatContactsBloc(this._getContacts, this._openConversation) : super(const ChatContactsState()) {
    on<ChatContactsStarted>(_load, transformer: restartable());
    on<ChatContactsSearchChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    // NOTE: droppable chặn bấm liên tiếp tạo nhiều request mở hội thoại.
    on<ChatContactOpened>(_open, transformer: droppable());
  }

  final GetChatContacts _getContacts;
  final OpenConversation _openConversation;
  Cancellation? _cancellation;

  Future<void> _load(ChatContactsStarted event, Emitter<ChatContactsState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final hasData = state.contacts.isNotEmpty;
    emit(state.copyWith(status: hasData ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true));
    final result = await _getContacts(cancellation: cancellation);
    if (cancellation.isCancelled) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: hasData ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (contacts) => emit(
        state.copyWith(
          status: contacts.isEmpty ? LoadStatus.empty : LoadStatus.success,
          contacts: contacts,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _open(ChatContactOpened event, Emitter<ChatContactsState> emit) async {
    if (state.openStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(openStatus: SubmitStatus.submitting, openingKey: event.contact.key, clearOpenFailure: true));
    final result = await _openConversation(event.contact);
    result.fold(
      (failure) => emit(state.copyWith(openStatus: SubmitStatus.failure, openFailure: failure)),
      (id) => emit(state.copyWith(openStatus: SubmitStatus.success, openedConversationId: id)),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
