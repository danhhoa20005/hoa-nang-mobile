import 'package:equatable/equatable.dart';

/// Thực thể liên hệ trong danh bạ trò chuyện (`GET /api/chat/contacts`).
///
/// Phụ huynh nhận danh sách giáo viên chủ nhiệm của con;
/// Giáo viên chủ nhiệm nhận danh sách phụ huynh của học sinh trong lớp.
class ChatContact extends Equatable {
  const ChatContact({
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

  @override
  List<Object?> get props => [
    userId,
    fullName,
    studentId,
    studentName,
    className,
  ];
}
