import 'package:equatable/equatable.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Tham số gửi tin nhắn [SendChatMessageUseCase].
class SendChatMessageParams extends Equatable {
  const SendChatMessageParams({
    required this.conversationId,
    required this.body,
  });

  final String conversationId;
  final String body;

  @override
  List<Object?> get props => [conversationId, body];
}

/// Tác vụ nghiệp vụ: Gửi tin nhắn mới trong cuộc trò chuyện (`POST /api/chat/conversations/:id/messages`).
class SendChatMessageUseCase {
  const SendChatMessageUseCase(this._repository);

  final ChatRepository _repository;

  Future<ChatMessage> call(SendChatMessageParams params) {
    return _repository.sendMessage(
      conversationId: params.conversationId,
      body: params.body,
    );
  }
}
