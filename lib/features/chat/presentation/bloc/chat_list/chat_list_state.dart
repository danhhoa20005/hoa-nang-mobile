import 'package:equatable/equatable.dart';
import '../../../domain/entities/chat_contact.dart';
import '../../../domain/entities/chat_conversation.dart';

/// Trạng thái tải danh sách cuộc trò chuyện.
enum ChatListStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của [ChatListBloc].
class ChatListState extends Equatable {
  const ChatListState({
    this.status = ChatListStatus.initial,
    this.conversations = const [],
    this.contacts = const [],
    this.requestGeneration = 0,
    this.isOpening = false,
    this.openedConversationId,
    this.openedContact,
    this.errorMessage,
  });

  /// Trạng thái tải dữ liệu hiện tại của màn hình danh sách trò chuyện.
  final ChatListStatus status;

  /// Danh sách các cuộc trò chuyện đã phát sinh tin nhắn.
  final List<ChatConversation> conversations;

  /// Danh bạ giáo viên chủ nhiệm / phụ huynh được phép nhắn tin.
  final List<ChatContact> contacts;

  /// Bộ đếm thế hệ yêu cầu nhằm loại bỏ kết quả cũ đến muộn.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang gọi API mở cuộc trò chuyện từ danh bạ.
  final bool isOpening;

  /// Mã cuộc trò chuyện vừa mở thành công để `BlocListener` điều hướng sang phòng chat.
  final String? openedConversationId;

  /// Liên hệ tương ứng với cuộc trò chuyện vừa mở.
  final ChatContact? openedContact;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng.
  final String? errorMessage;

  ChatListState copyWith({
    ChatListStatus? status,
    List<ChatConversation>? conversations,
    List<ChatContact>? contacts,
    int? requestGeneration,
    bool? isOpening,
    String? openedConversationId,
    ChatContact? openedContact,
    String? errorMessage,
    bool clearOpened = false,
    bool clearError = false,
  }) {
    return ChatListState(
      status: status ?? this.status,
      conversations: conversations ?? this.conversations,
      contacts: contacts ?? this.contacts,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      isOpening: isOpening ?? this.isOpening,
      openedConversationId: clearOpened
          ? null
          : (openedConversationId ?? this.openedConversationId),
      openedContact: clearOpened ? null : (openedContact ?? this.openedContact),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    conversations,
    contacts,
    requestGeneration,
    isOpening,
    openedConversationId,
    openedContact,
    errorMessage,
  ];
}
