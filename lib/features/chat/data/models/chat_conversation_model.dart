import '../../domain/entities/chat_conversation.dart';

/// Mô hình dữ liệu giải mã JSON của cuộc trò chuyện (`GET /api/chat/conversations`).
///
/// Đối chiếu `conversationView` trong `chatController.js`:
/// `{ _id, otherUser: { _id, username, profile: { fullName } }, student: { _id, fullName, className }, lastMessageText, lastMessageAt, unreadCount, archived }`
class ChatConversationModel {
  const ChatConversationModel({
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

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    final otherUser = json['otherUser'];
    String otherUserId = '';
    String otherUserName = 'Người dùng';
    if (otherUser is Map<String, dynamic>) {
      otherUserId = (otherUser['_id'] ?? otherUser['id'] ?? '').toString();
      final profile = otherUser['profile'];
      if (profile is Map<String, dynamic> &&
          profile['fullName'] != null &&
          profile['fullName'].toString().trim().isNotEmpty) {
        otherUserName = profile['fullName'].toString().trim();
      } else if (otherUser['username'] != null) {
        otherUserName = otherUser['username'].toString();
      }
    } else if (otherUser != null) {
      otherUserId = otherUser.toString();
    }

    final student = json['student'];
    String studentId = '';
    String studentName = '';
    String className = '';
    if (student is Map<String, dynamic>) {
      studentId = (student['_id'] ?? student['id'] ?? '').toString();
      studentName = (student['fullName'] ?? '').toString();
      className = (student['className'] ?? '').toString();
    } else if (student != null) {
      studentId = student.toString();
    }

    return ChatConversationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      studentId: studentId,
      studentName: studentName,
      className: className,
      lastMessageText: (json['lastMessageText'] ?? '').toString(),
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.tryParse(json['lastMessageAt'].toString())
          : null,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      archived: json['archived'] == true,
    );
  }

  ChatConversation toEntity() {
    return ChatConversation(
      id: id,
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      studentId: studentId,
      studentName: studentName,
      className: className,
      lastMessageText: lastMessageText,
      lastMessageAt: lastMessageAt,
      unreadCount: unreadCount,
      archived: archived,
    );
  }
}
