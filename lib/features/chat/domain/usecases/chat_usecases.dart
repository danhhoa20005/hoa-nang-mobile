import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/chat_entities.dart';
import '../repositories/chat_repository.dart';

/// Giới hạn độ dài tin nhắn theo backend (`chatController.sendMessage`).
abstract final class ChatRules {
  static const int maxBody = 2000;
  static const int pageSize = 30;

  static bool isValidBody(String body) {
    final trimmed = body.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxBody;
  }
}

class GetConversations {
  const GetConversations(this._repo);
  final ChatRepository _repo;

  Future<Result<ConversationPage>> call({int page = 1, bool archived = false, Cancellation? cancellation}) => archived
      ? _repo.getConversations(page: page, archived: true, cancellation: cancellation)
      : _repo.getConversations(page: page, cancellation: cancellation);
}

class GetConversation {
  const GetConversation(this._repo);
  final ChatRepository _repo;

  Future<Result<Conversation>> call(String id, {Cancellation? cancellation}) =>
      _repo.getConversation(id, cancellation: cancellation);
}

class GetChatContacts {
  const GetChatContacts(this._repo);
  final ChatRepository _repo;

  Future<Result<List<ChatContact>>> call({String? search, Cancellation? cancellation}) =>
      _repo.getContacts(search: search, cancellation: cancellation);
}

class OpenConversation {
  const OpenConversation(this._repo);
  final ChatRepository _repo;

  Future<Result<String>> call(ChatContact contact) =>
      _repo.openConversation(userId: contact.userId, studentId: contact.studentId);
}

class GetMessages {
  const GetMessages(this._repo);
  final ChatRepository _repo;

  Future<Result<MessageBatch>> call(String conversationId, {String? before, Cancellation? cancellation}) =>
      _repo.getMessages(conversationId, before: before, limit: ChatRules.pageSize, cancellation: cancellation);
}

class SendMessage {
  const SendMessage(this._repo);
  final ChatRepository _repo;

  /// NOTE: Không tự gửi lại khi lỗi — người dùng chủ động bấm "Gửi lại".
  Future<Result<ChatMessage>> call(String conversationId, String body) =>
      _repo.sendMessage(conversationId, body.trim());
}

class EditMessage {
  const EditMessage(this._repo);
  final ChatRepository _repo;

  Future<Result<ChatMessage>> call(String conversationId, String messageId, String body) =>
      _repo.editMessage(conversationId, messageId, body.trim());
}

class DeleteMessage {
  const DeleteMessage(this._repo);
  final ChatRepository _repo;

  Future<Result<ChatMessage>> call(String conversationId, String messageId) =>
      _repo.deleteMessage(conversationId, messageId);
}

class MarkConversationRead {
  const MarkConversationRead(this._repo);
  final ChatRepository _repo;

  Future<Result<int>> call(String conversationId, {String? upTo}) => _repo.markRead(conversationId, upTo: upTo);
}
