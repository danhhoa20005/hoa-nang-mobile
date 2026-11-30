import '../../../../core/network/api_response.dart';
import '../../domain/entities/chat_entities.dart';

/// Mapper DTO `/chat/*` — đối chiếu response thật (docs/02_API_CONTRACT.md, mục Chat).
abstract final class ChatMapper {
  static Conversation conversation(JsonMap json) {
    final other = json.obj('otherUser') ?? const <String, Object?>{};
    final profile = other.obj('profile') ?? const <String, Object?>{};
    final student = json.obj('student') ?? const <String, Object?>{};
    final otherName = profile.str('fullName');
    return Conversation(
      id: json.id('_id') ?? '',
      otherUserId: other.id('_id') ?? json.id('otherUser') ?? '',
      otherName: (otherName == null || otherName.isEmpty) ? other.strOr('username') : otherName,
      studentId: student.id('_id') ?? json.id('student') ?? '',
      studentName: student.strOr('fullName'),
      className: student.strOr('className'),
      lastMessageText: json.strOr('lastMessageText'),
      lastMessageAt: json.dateTime('lastMessageAt'),
      unreadCount: json.intOr('unreadCount'),
    );
  }

  static ChatContact contact(JsonMap json) => ChatContact(
    userId: json.id('userId') ?? '',
    fullName: json.strOr('fullName'),
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName'),
    className: json.strOr('className'),
  );

  static ChatMessage message(JsonMap json) {
    final deleted = json.boolOr('deleted') || json['deletedAt'] != null;
    return ChatMessage(
      id: json.id('_id') ?? '',
      senderId: json.id('senderId') ?? '',
      // SECURITY: tin đã xóa không hiển thị nội dung cũ dù server có trả.
      body: deleted ? '' : json.strOr('body'),
      createdAt: json.dateTime('createdAt'),
      readAt: json.dateTime('readAt'),
      edited: json.boolOr('edited') || json['editedAt'] != null,
      deleted: deleted,
    );
  }
}
