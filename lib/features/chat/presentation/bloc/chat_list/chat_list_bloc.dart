import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/usecases/get_chat_contacts_usecase.dart';
import '../../../domain/usecases/get_chat_conversations_usecase.dart';
import '../../../domain/usecases/open_chat_conversation_usecase.dart';
import 'chat_list_event.dart';
import 'chat_list_state.dart';

/// Bloc quản lý danh sách cuộc trò chuyện và danh bạ liên hệ Phụ huynh - Giáo viên (`P1-01`).
class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  ChatListBloc({
    required this.getConversationsUseCase,
    required this.getContactsUseCase,
    required this.openConversationUseCase,
  }) : super(const ChatListState()) {
    on<ChatListRequested>(_onChatListRequested);
    on<ChatContactConversationOpened>(_onChatContactConversationOpened);
    on<ChatOpenedNavigationCleared>(_onChatOpenedNavigationCleared);
  }

  final GetChatConversationsUseCase getConversationsUseCase;
  final GetChatContactsUseCase getContactsUseCase;
  final OpenChatConversationUseCase openConversationUseCase;

  /// Tải danh sách cuộc trò chuyện và danh bạ liên hệ, bảo vệ bằng `requestGeneration`.
  Future<void> _onChatListRequested(
    ChatListRequested event,
    Emitter<ChatListState> emit,
  ) async {
    final nextGen = state.requestGeneration + 1;
    emit(
      state.copyWith(
        status: ChatListStatus.loading,
        requestGeneration: nextGen,
        clearError: true,
      ),
    );

    try {
      final conversations = await getConversationsUseCase();
      final contacts = await getContactsUseCase(search: event.search);
      if (emit.isDone || state.requestGeneration != nextGen) return;

      final isEmpty = conversations.isEmpty && contacts.isEmpty;
      emit(
        state.copyWith(
          status: isEmpty ? ChatListStatus.empty : ChatListStatus.success,
          conversations: conversations,
          contacts: contacts,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: ChatListStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Mở hoặc tạo mới cuộc trò chuyện từ một liên hệ trong danh bạ, chặn gửi trùng bằng `isOpening`.
  Future<void> _onChatContactConversationOpened(
    ChatContactConversationOpened event,
    Emitter<ChatListState> emit,
  ) async {
    if (state.isOpening) return;
    emit(state.copyWith(isOpening: true, clearError: true, clearOpened: true));

    try {
      final conversationId = await openConversationUseCase(
        OpenChatConversationParams(
          userId: event.contact.userId,
          studentId: event.contact.studentId,
        ),
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isOpening: false,
          openedConversationId: conversationId,
          openedContact: event.contact,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isOpening: false, errorMessage: error.userMessage));
    }
  }

  /// Xóa cờ điều hướng sau khi đã chuyển sang màn hình phòng chat.
  void _onChatOpenedNavigationCleared(
    ChatOpenedNavigationCleared event,
    Emitter<ChatListState> emit,
  ) {
    emit(state.copyWith(clearOpened: true));
  }
}
