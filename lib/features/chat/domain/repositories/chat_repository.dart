import '../entities/chat_contact.dart';
import '../entities/chat_conversation.dart';
import '../entities/chat_message.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Nhắn tin Phụ huynh - Giáo viên (`chat`).
abstract interface class ChatRepository {
  /// Tải danh bạ liên hệ được phép nhắn tin (`GET /api/chat/contacts`).
  Future<List<ChatContact>> getContacts({String? search});

  /// Tải danh sách cuộc trò chuyện hiện có (`GET /api/chat/conversations`).
  Future<List<ChatConversation>> getConversations({bool archived = false});

  /// Mở hoặc tạo mới cuộc trò chuyện theo cặp người nhận và học sinh (`POST /api/chat/conversations`).
  Future<String> openConversation({
    required String userId,
    required String studentId,
  });

  /// Tải danh sách tin nhắn trong cuộc trò chuyện (`GET /api/chat/conversations/:id/messages`).
  Future<List<ChatMessage>> getMessages({
    required String conversationId,
    int limit = 30,
  });

  /// Gửi tin nhắn mới (`POST /api/chat/conversations/:id/messages`).
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String body,
  });

  /// Đánh dấu đã đọc các tin nhắn trong cuộc trò chuyện (`PATCH /api/chat/conversations/:id/read`).
  Future<int> markConversationRead(String conversationId);
}
