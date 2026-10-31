import '../../domain/entities/chat_message.dart';

/// Mô hình dữ liệu giải mã JSON của tin nhắn (`messageView` trong `chatController.js`).
class ChatMessageModel {
  const ChatMessageModel({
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

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final deleted = json['deleted'] == true || json['deletedAt'] != null;
    final edited = json['edited'] == true || json['editedAt'] != null;
    return ChatMessageModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      conversationId: (json['conversationId'] ?? '').toString(),
      senderId: (json['senderId'] ?? '').toString(),
      body: deleted ? '' : (json['body'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      deleted: deleted,
      edited: edited,
    );
  }

  ChatMessage toEntity() {
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      body: body,
      createdAt: createdAt,
      deleted: deleted,
      edited: edited,
    );
  }
}
