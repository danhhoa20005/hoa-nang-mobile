import '../../domain/entities/chat_contact.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

/// Triển khai [ChatRepository] kết nối với [ChatRemoteDataSource].
class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl({required this.remoteDataSource});

  final ChatRemoteDataSource remoteDataSource;

  @override
  Future<List<ChatContact>> getContacts({String? search}) async {
    final models = await remoteDataSource.getContacts(search: search);
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<List<ChatConversation>> getConversations({
    bool archived = false,
  }) async {
    final models = await remoteDataSource.getConversations(archived: archived);
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<String> openConversation({
    required String userId,
    required String studentId,
  }) {
    return remoteDataSource.openConversation(
      userId: userId,
      studentId: studentId,
    );
  }

  @override
  Future<List<ChatMessage>> getMessages({
    required String conversationId,
    int limit = 30,
  }) async {
    final models = await remoteDataSource.getMessages(
      conversationId: conversationId,
      limit: limit,
    );
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String body,
  }) async {
    final model = await remoteDataSource.sendMessage(
      conversationId: conversationId,
      body: body,
    );
    return model.toEntity();
  }

  @override
  Future<int> markConversationRead(String conversationId) {
    return remoteDataSource.markConversationRead(conversationId);
  }
}
