import 'package:equatable/equatable.dart';
import '../../../domain/entities/chat_message.dart';

/// Trạng thái tải tin nhắn của phòng trò chuyện.
enum ChatRoomStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của [ChatRoomBloc].
class ChatRoomState extends Equatable {
  const ChatRoomState({
    this.status = ChatRoomStatus.initial,
    this.activeConversationId = '',
    this.messages = const [],
    this.requestGeneration = 0,
    this.isSending = false,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách tin nhắn.
  final ChatRoomStatus status;

  /// Mã cuộc trò chuyện đang mở để chống lẫn dữ liệu khi chuyển phòng.
  final String activeConversationId;

  /// Danh sách tin nhắn theo thứ tự thời gian tăng dần.
  final List<ChatMessage> messages;

  /// Bộ đếm thế hệ yêu cầu nhằm bỏ qua phản hồi của lần tải cũ.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang gửi tin nhắn mới.
  final bool isSending;

  /// Thông báo lỗi tiếng Việt hiển thị trên giao diện.
  final String? errorMessage;

  ChatRoomState copyWith({
    ChatRoomStatus? status,
    String? activeConversationId,
    List<ChatMessage>? messages,
    int? requestGeneration,
    bool? isSending,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatRoomState(
      status: status ?? this.status,
      activeConversationId: activeConversationId ?? this.activeConversationId,
      messages: messages ?? this.messages,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      isSending: isSending ?? this.isSending,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeConversationId,
    messages,
    requestGeneration,
    isSending,
    errorMessage,
  ];
}
