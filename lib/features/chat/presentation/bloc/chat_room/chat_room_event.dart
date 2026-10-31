import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện của [ChatRoomBloc] quản lý tin nhắn trong một cuộc trò chuyện.
sealed class ChatRoomEvent extends Equatable {
  const ChatRoomEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải danh sách tin nhắn và đánh dấu đã đọc cuộc trò chuyện:
/// - (1) Nguồn kích hoạt: Khởi tạo [ChatRoomPage] hoặc người dùng bấm làm mới tại [ChatRoomForm].
/// - (2) Dữ liệu truyền vào: Mã cuộc trò chuyện [conversationId].
/// - (3) Trạng thái/UseCase thực thi: Tăng `requestGeneration`, gọi [GetChatMessagesUseCase] và [MarkChatConversationReadUseCase].
final class ChatRoomMessagesRequested extends ChatRoomEvent {
  const ChatRoomMessagesRequested(this.conversationId);

  final String conversationId;

  @override
  List<Object?> get props => [conversationId];
}

/// Sự kiện gửi một tin nhắn mới trong cuộc trò chuyện:
/// - (1) Nguồn kích hoạt: Người dùng nhập nội dung và bấm nút Gửi trên [ChatMessageInputBar].
/// - (2) Dữ liệu truyền vào: Nội dung tin nhắn [body] (1–2000 ký tự).
/// - (3) Trạng thái/UseCase thực thi: Kiểm tra `isSending`, xác thực độ dài 1–2000 ký tự và gọi [SendChatMessageUseCase].
final class ChatRoomMessageSubmitted extends ChatRoomEvent {
  const ChatRoomMessageSubmitted(this.body);

  final String body;

  @override
  List<Object?> get props => [body];
}
