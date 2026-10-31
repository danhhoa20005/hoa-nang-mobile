import '../../domain/entities/chat_contact.dart';

/// Mô hình dữ liệu giải mã JSON của liên hệ trò chuyện (`GET /api/chat/contacts`).
class ChatContactModel {
  const ChatContactModel({
    required this.userId,
    required this.fullName,
    required this.studentId,
    required this.studentName,
    required this.className,
  });

  final String userId;
  final String fullName;
  final String studentId;
  final String studentName;
  final String className;

  factory ChatContactModel.fromJson(Map<String, dynamic> json) {
    return ChatContactModel(
      userId: (json['userId'] ?? json['_id'] ?? '').toString(),
      fullName: (json['fullName'] ?? 'Liên hệ').toString(),
      studentId: (json['studentId'] ?? '').toString(),
      studentName: (json['studentName'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
    );
  }

  ChatContact toEntity() {
    return ChatContact(
      userId: userId,
      fullName: fullName,
      studentId: studentId,
      studentName: studentName,
      className: className,
    );
  }
}
