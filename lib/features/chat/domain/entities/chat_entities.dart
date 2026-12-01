import 'package:equatable/equatable.dart';

/// Một cuộc trò chuyện phụ huynh ↔ giáo viên gắn với một học sinh.
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.otherUserId,
    required this.otherName,
    required this.studentId,
    required this.studentName,
    this.className = '',
    this.lastMessageText = '',
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  final String id;
  final String otherUserId;
  final String otherName;
  final String studentId;
  final String studentName;
  final String className;
  final String lastMessageText;
  final DateTime? lastMessageAt;
  final int unreadCount;

  /// Tìm kiếm phía client theo tên người nhận, tên bé, lớp (không phân biệt hoa thường).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return otherName.toLowerCase().contains(q) ||
        studentName.toLowerCase().contains(q) ||
        className.toLowerCase().contains(q);
  }

  @override
  List<Object?> get props => [
    id,
    otherUserId,
    otherName,
    studentId,
    studentName,
    className,
    lastMessageText,
    lastMessageAt,
    unreadCount,
  ];
}

/// Một trang danh sách hội thoại.
class ConversationPage extends Equatable {
  const ConversationPage({required this.items, required this.page, required this.hasMore});

  final List<Conversation> items;
  final int page;
  final bool hasMore;

  @override
  List<Object?> get props => [items, page, hasMore];
}

/// Người có thể nhắn tin (giáo viên chủ nhiệm hoặc phụ huynh) theo từng học sinh.
class ChatContact extends Equatable {
  const ChatContact({
    required this.userId,
    required this.fullName,
    required this.studentId,
    required this.studentName,
    this.className = '',
  });

  final String userId;
  final String fullName;
  final String studentId;
  final String studentName;
  final String className;

  String get key => '$userId:$studentId';

  @override
  List<Object?> get props => [userId, fullName, studentId, studentName, className];
}

/// Tin nhắn đã lưu trên server.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.body,
    this.createdAt,
    this.readAt,
    this.edited = false,
    this.deleted = false,
  });

  final String id;
  final String senderId;
  final String body;
  final DateTime? createdAt;
  final DateTime? readAt;
  final bool edited;
  final bool deleted;

  @override
  List<Object?> get props => [id, senderId, body, createdAt, readAt, edited, deleted];
}

/// Một lô tin nhắn (cũ → mới) và cờ còn tin cũ hơn.
class MessageBatch extends Equatable {
  const MessageBatch({required this.items, required this.hasMore});

  final List<ChatMessage> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
