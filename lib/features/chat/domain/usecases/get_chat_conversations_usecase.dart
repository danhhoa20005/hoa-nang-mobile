import '../entities/chat_conversation.dart';
import '../repositories/chat_repository.dart';

/// Tác vụ nghiệp vụ: Tải danh sách cuộc trò chuyện của người dùng (`GET /api/chat/conversations`).
class GetChatConversationsUseCase {
  const GetChatConversationsUseCase(this._repository);

  final ChatRepository _repository;

  Future<List<ChatConversation>> call({bool archived = false}) {
    return _repository.getConversations(archived: archived);
  }
}
