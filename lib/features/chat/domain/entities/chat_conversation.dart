import 'package:equatable/equatable.dart';

/// Thực thể cuộc trò chuyện giữa Phụ huynh và Giáo viên chủ nhiệm (`GET /api/chat/conversations`).
class ChatConversation extends Equatable {
  const ChatConversation({
    required this.id,
    required this.otherUserId,
    required this.otherUserName,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.lastMessageText,
    required this.unreadCount,
    required this.archived,
    this.lastMessageAt,
  });

  final String id;
  final String otherUserId;
  final String otherUserName;
  final String studentId;
  final String studentName;
  final String className;
  final String lastMessageText;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool archived;

  ChatConversation copyWith({
    String? lastMessageText,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? archived,
  }) {
    return ChatConversation(
      id: id,
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      studentId: studentId,
      studentName: studentName,
      className: className,
      lastMessageText: lastMessageText ?? this.lastMessageText,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      archived: archived ?? this.archived,
    );
  }

  @override
  List<Object?> get props => [
    id,
    otherUserId,
    otherUserName,
    studentId,
    studentName,
    className,
    lastMessageText,
    lastMessageAt,
    unreadCount,
    archived,
  ];
}
