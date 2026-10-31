import '../repositories/chat_repository.dart';

/// Tác vụ nghiệp vụ: Đánh dấu đã đọc các tin nhắn trong cuộc trò chuyện (`PATCH /api/chat/conversations/:id/read`).
class MarkChatConversationReadUseCase {
  const MarkChatConversationReadUseCase(this._repository);

  final ChatRepository _repository;

  Future<int> call(String conversationId) {
    return _repository.markConversationRead(conversationId);
  }
}
