import 'package:equatable/equatable.dart';

/// Thực thể tin nhắn trong một cuộc trò chuyện (`GET / POST /api/chat/conversations/:id/messages`).
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.deleted,
    required this.edited,
    this.createdAt,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String body;
  final DateTime? createdAt;
  final bool deleted;
  final bool edited;

  /// Kiểm tra tin nhắn có phải do người dùng hiện tại gửi hay không.
  bool isMine(String currentUserId) => senderId == currentUserId;

  @override
  List<Object?> get props => [
    id,
    conversationId,
    senderId,
    body,
    createdAt,
    deleted,
    edited,
  ];
}
