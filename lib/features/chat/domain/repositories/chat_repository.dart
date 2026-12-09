import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/chat_entities.dart';

/// Truy cập `/chat/*`. Backend kiểm tra lại quan hệ phụ huynh–giáo viên–học sinh
/// ở mọi request; hội thoại không còn liên quan sẽ trả 404.
abstract interface class ChatRepository {
  Future<Result<ConversationPage>> getConversations({
    int page = 1,
    int limit = 20,
    bool archived = false,
    Cancellation? cancellation,
  });

  Future<Result<Conversation>> getConversation(String id, {Cancellation? cancellation});

  Future<Result<List<ChatContact>>> getContacts({String? search, Cancellation? cancellation});

  /// Mở hoặc tạo hội thoại; trả về ID hội thoại.
  Future<Result<String>> openConversation({required String userId, required String studentId});

  /// Tin nhắn theo cursor `before` (ID tin cũ nhất đang có); null = mới nhất.
  Future<Result<MessageBatch>> getMessages(
    String conversationId, {
    String? before,
    int limit = 30,
    Cancellation? cancellation,
  });

  Future<Result<ChatMessage>> sendMessage(String conversationId, String body);

  Future<Result<ChatMessage>> editMessage(String conversationId, String messageId, String body);

  Future<Result<ChatMessage>> deleteMessage(String conversationId, String messageId);

  /// Đánh dấu đã đọc tới tin [upTo]; trả số tin chưa đọc còn lại.
  Future<Result<int>> markRead(String conversationId, {String? upTo});

  /// Tổng số tin nhắn chưa đọc từ máy chủ (`GET /chat/unread`).
  Future<Result<int>> getUnreadCount({Cancellation? cancellation});

  /// Lưu trữ hoặc khôi phục cuộc trò chuyện (`PATCH /chat/conversations/:id/archive`).
  Future<Result<bool>> setArchived(String conversationId, {bool archived = true});
}

/// Hợp đồng mở rộng trả đầy đủ danh sách tóm tắt hội thoại chưa đọc từ `GET /chat/unread`.
///
/// NOTE: Tách sub-interface + extension fallback để tương thích 100% với các test double
/// chỉ triển khai [ChatRepository].
abstract interface class ChatUnreadDetailsRepository {
  Future<Result<UnreadChatSnapshot>> getUnreadSnapshot({Cancellation? cancellation});
}

extension ChatRepositoryUnreadX on ChatRepository {
  Future<Result<UnreadChatSnapshot>> getUnreadSnapshotOrFallback({Cancellation? cancellation}) async {
    if (this is ChatUnreadDetailsRepository) {
      return (this as ChatUnreadDetailsRepository).getUnreadSnapshot(cancellation: cancellation);
    }
    final countResult = await getUnreadCount(cancellation: cancellation);
    return countResult.map((total) => UnreadChatSnapshot(total: total));
  }
}

/// Hợp đồng kiểm duyệt nội dung UGC & chặn 1:1 theo phạm vi trường (`POST /chat/reports`, `/chat/blocks*` — `HN9-013`).
///
/// NOTE: Tách sub-interface + extension fallback tương tự [ChatUnreadDetailsRepository] để tương thích 100%
/// với các test double chỉ triển khai [ChatRepository].
abstract interface class ChatSafetyModerationRepository {
  Future<Result<bool>> reportMessage({
    required String conversationId,
    required String messageId,
    required String reason,
    String note = '',
  });

  Future<Result<Set<String>>> getBlockedUserIds({Cancellation? cancellation});

  Future<Result<bool>> setUserBlocked({
    required String blockedUserId,
    String? conversationId,
    bool blocked = true,
    String reason = 'other',
  });
}

extension ChatRepositorySafetyX on ChatRepository {
  bool get supportsSafetyModeration => this is ChatSafetyModerationRepository;

  Future<Result<Set<String>>> getBlockedUserIdsOrEmpty({Cancellation? cancellation}) async {
    if (this is ChatSafetyModerationRepository) {
      return (this as ChatSafetyModerationRepository).getBlockedUserIds(cancellation: cancellation);
    }
    return const Result.success(<String>{});
  }
}
