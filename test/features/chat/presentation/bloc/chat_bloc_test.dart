import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/chat/domain/entities/chat_contact.dart';
import 'package:hoa_nang_mobile/features/chat/domain/entities/chat_conversation.dart';
import 'package:hoa_nang_mobile/features/chat/domain/entities/chat_message.dart';
import 'package:hoa_nang_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/get_chat_contacts_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/get_chat_conversations_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/get_chat_messages_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/mark_chat_conversation_read_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/open_chat_conversation_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/send_chat_message_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/presentation/bloc/chat_list/chat_list_bloc.dart';
import 'package:hoa_nang_mobile/features/chat/presentation/bloc/chat_list/chat_list_event.dart';
import 'package:hoa_nang_mobile/features/chat/presentation/bloc/chat_list/chat_list_state.dart';
import 'package:hoa_nang_mobile/features/chat/presentation/bloc/chat_room/chat_room_bloc.dart';
import 'package:hoa_nang_mobile/features/chat/presentation/bloc/chat_room/chat_room_event.dart';
import 'package:hoa_nang_mobile/features/chat/presentation/bloc/chat_room/chat_room_state.dart';

class _FakeChatRepository implements ChatRepository {
  @override
  Future<List<ChatContact>> getContacts({String? search}) async {
    return const [
      ChatContact(
        userId: 'teacher_1',
        fullName: 'Cô Nguyễn Thị Lan',
        studentId: 'student_1',
        studentName: 'Bé Minh An',
        className: 'Mầm 1',
      ),
    ];
  }

  @override
  Future<List<ChatConversation>> getConversations({
    bool archived = false,
  }) async {
    return const [
      ChatConversation(
        id: 'conv_1',
        otherUserId: 'teacher_1',
        otherUserName: 'Cô Nguyễn Thị Lan',
        studentId: 'student_1',
        studentName: 'Bé Minh An',
        className: 'Mầm 1',
        lastMessageText: 'Chào phụ huynh ạ',
        unreadCount: 1,
        archived: false,
      ),
    ];
  }

  @override
  Future<String> openConversation({
    required String userId,
    required String studentId,
  }) async {
    return 'conv_opened_1';
  }

  @override
  Future<List<ChatMessage>> getMessages({
    required String conversationId,
    int limit = 30,
  }) async {
    return [
      ChatMessage(
        id: 'msg_1',
        conversationId: conversationId,
        senderId: 'teacher_1',
        body: 'Chào phụ huynh ạ',
        deleted: false,
        edited: false,
      ),
    ];
  }

  @override
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String body,
  }) async {
    return ChatMessage(
      id: 'msg_2',
      conversationId: conversationId,
      senderId: 'parent_1',
      body: body,
      deleted: false,
      edited: false,
    );
  }

  @override
  Future<int> markConversationRead(String conversationId) async => 0;
}

void main() {
  late _FakeChatRepository repository;

  setUp(() {
    repository = _FakeChatRepository();
  });

  group('ChatListBloc & ChatRoomBloc (P1-01)', () {
    blocTest<ChatListBloc, ChatListState>(
      'tải danh sách cuộc trò chuyện và danh bạ thành công',
      build: () => ChatListBloc(
        getConversationsUseCase: GetChatConversationsUseCase(repository),
        getContactsUseCase: GetChatContactsUseCase(repository),
        openConversationUseCase: OpenChatConversationUseCase(repository),
      ),
      act: (bloc) => bloc.add(const ChatListRequested()),
      expect: () => [
        isA<ChatListState>()
            .having((s) => s.status, 'status', ChatListStatus.loading)
            .having((s) => s.requestGeneration, 'requestGeneration', 1),
        isA<ChatListState>()
            .having((s) => s.status, 'status', ChatListStatus.success)
            .having((s) => s.conversations.length, 'conversations.length', 1)
            .having((s) => s.contacts.length, 'contacts.length', 1),
      ],
    );

    blocTest<ChatRoomBloc, ChatRoomState>(
      'tải tin nhắn phòng chat và gửi tin nhắn mới hợp lệ',
      build: () => ChatRoomBloc(
        getMessagesUseCase: GetChatMessagesUseCase(repository),
        sendMessageUseCase: SendChatMessageUseCase(repository),
        markReadUseCase: MarkChatConversationReadUseCase(repository),
      ),
      act: (bloc) async {
        bloc.add(const ChatRoomMessagesRequested('conv_1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChatRoomMessageSubmitted('Cảm ơn cô giáo ạ!'));
      },
      expect: () => [
        isA<ChatRoomState>()
            .having((s) => s.status, 'status', ChatRoomStatus.loading)
            .having((s) => s.activeConversationId, 'activeId', 'conv_1'),
        isA<ChatRoomState>()
            .having((s) => s.status, 'status', ChatRoomStatus.success)
            .having((s) => s.messages.length, 'messages.length', 1),
        isA<ChatRoomState>().having((s) => s.isSending, 'isSending', true),
        isA<ChatRoomState>()
            .having((s) => s.isSending, 'isSending', false)
            .having((s) => s.messages.length, 'messages.length', 2),
      ],
    );
  });
}
