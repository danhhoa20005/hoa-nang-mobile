import 'package:equatable/equatable.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Tham số tải tin nhắn [GetChatMessagesUseCase].
class GetChatMessagesParams extends Equatable {
  const GetChatMessagesParams({required this.conversationId, this.limit = 30});

  final String conversationId;
  final int limit;

  @override
  List<Object?> get props => [conversationId, limit];
}

/// Tác vụ nghiệp vụ: Tải danh sách tin nhắn của một cuộc trò chuyện (`GET /api/chat/conversations/:id/messages`).
class GetChatMessagesUseCase {
  const GetChatMessagesUseCase(this._repository);

  final ChatRepository _repository;

  Future<List<ChatMessage>> call(GetChatMessagesParams params) {
    return _repository.getMessages(
      conversationId: params.conversationId,
      limit: params.limit,
    );
  }
}
