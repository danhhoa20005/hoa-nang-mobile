import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/chat_contact_model.dart';
import '../models/chat_conversation_model.dart';
import '../models/chat_message_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Nhắn tin (`chat`).
abstract interface class ChatRemoteDataSource {
  Future<List<ChatContactModel>> getContacts({String? search});
  Future<List<ChatConversationModel>> getConversations({bool archived = false});
  Future<String> openConversation({
    required String userId,
    required String studentId,
  });
  Future<List<ChatMessageModel>> getMessages({
    required String conversationId,
    int limit = 30,
  });
  Future<ChatMessageModel> sendMessage({
    required String conversationId,
    required String body,
  });
  Future<int> markConversationRead(String conversationId);
}

/// Triển khai [ChatRemoteDataSource] gọi [ApiClient].
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  const ChatRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ChatContactModel>> getContacts({String? search}) async {
    final response = await _apiClient.get(
      ApiEndpoints.chatContacts,
      queryParameters: {
        'limit': 50,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ChatContactModel.fromJson)
        .toList();
  }

  @override
  Future<List<ChatConversationModel>> getConversations({
    bool archived = false,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.chatConversations,
      queryParameters: {'limit': 50, if (archived) 'archived': 'true'},
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ChatConversationModel.fromJson)
        .toList();
  }

  @override
  Future<String> openConversation({
    required String userId,
    required String studentId,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.chatConversations,
      data: {'userId': userId, 'studentId': studentId},
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    final id = data is Map<String, dynamic>
        ? (data['_id'] ?? data['id'] ?? '').toString()
        : '';
    if (id.isEmpty) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Không thể khởi tạo cuộc trò chuyện.',
      );
    }
    return id;
  }

  @override
  Future<List<ChatMessageModel>> getMessages({
    required String conversationId,
    int limit = 30,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.chatMessages(conversationId),
      queryParameters: {'limit': limit},
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ChatMessageModel.fromJson)
        .toList();
  }

  @override
  Future<ChatMessageModel> sendMessage({
    required String conversationId,
    required String body,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.chatMessages(conversationId),
      data: {'body': body.trim()},
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi gửi tin nhắn không hợp lệ.',
      );
    }
    return ChatMessageModel.fromJson(data);
  }

  @override
  Future<int> markConversationRead(String conversationId) async {
    final response = await _apiClient.patch(
      ApiEndpoints.markChatConversationRead(conversationId),
    );
    if (response is Map<String, dynamic>) {
      return (response['unreadCount'] as num?)?.toInt() ?? 0;
    }
    return 0;
  }
}
