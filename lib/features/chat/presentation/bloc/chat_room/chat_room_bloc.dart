import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/usecases/get_chat_messages_usecase.dart';
import '../../../domain/usecases/mark_chat_conversation_read_usecase.dart';
import '../../../domain/usecases/send_chat_message_usecase.dart';
import 'chat_room_event.dart';
import 'chat_room_state.dart';

/// Bloc quản lý luồng tin nhắn trong một cuộc trò chuyện (`ChatRoomBloc`).
class ChatRoomBloc extends Bloc<ChatRoomEvent, ChatRoomState> {
  ChatRoomBloc({
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
    required this.markReadUseCase,
  }) : super(const ChatRoomState()) {
    on<ChatRoomMessagesRequested>(_onMessagesRequested);
    on<ChatRoomMessageSubmitted>(_onMessageSubmitted);
  }

  final GetChatMessagesUseCase getMessagesUseCase;
  final SendChatMessageUseCase sendMessageUseCase;
  final MarkChatConversationReadUseCase markReadUseCase;

  /// Tải danh sách tin nhắn theo `conversationId`, xóa dữ liệu phòng cũ và đánh dấu đã đọc.
  Future<void> _onMessagesRequested(
    ChatRoomMessagesRequested event,
    Emitter<ChatRoomState> emit,
  ) async {
    final nextGen = state.requestGeneration + 1;
    final switchingRoom = state.activeConversationId != event.conversationId;

    emit(
      state.copyWith(
        status: ChatRoomStatus.loading,
        activeConversationId: event.conversationId,
        messages: switchingRoom ? const [] : state.messages,
        requestGeneration: nextGen,
        clearError: true,
      ),
    );

    try {
      final messages = await getMessagesUseCase(
        GetChatMessagesParams(conversationId: event.conversationId, limit: 40),
      );
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: messages.isEmpty
              ? ChatRoomStatus.empty
              : ChatRoomStatus.success,
          messages: messages,
        ),
      );

      if (messages.isNotEmpty) {
        await markReadUseCase(event.conversationId);
      }
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: ChatRoomStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Kiểm tra độ dài 1–2000 ký tự, chặn gửi trùng bằng `isSending` và gửi tin nhắn mới.
  Future<void> _onMessageSubmitted(
    ChatRoomMessageSubmitted event,
    Emitter<ChatRoomState> emit,
  ) async {
    if (state.isSending || state.activeConversationId.isEmpty) return;

    final trimmed = event.body.trim();
    if (trimmed.isEmpty || trimmed.length > 2000) {
      emit(
        state.copyWith(
          errorMessage: 'Tin nhắn phải có độ dài từ 1 đến 2000 ký tự.',
        ),
      );
      return;
    }

    emit(state.copyWith(isSending: true, clearError: true));
    try {
      final created = await sendMessageUseCase(
        SendChatMessageParams(
          conversationId: state.activeConversationId,
          body: trimmed,
        ),
      );
      if (emit.isDone) return;

      final updated = [...state.messages, created];
      emit(
        state.copyWith(
          status: ChatRoomStatus.success,
          messages: updated,
          isSending: false,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isSending: false, errorMessage: error.userMessage));
    }
  }
}
