import 'package:equatable/equatable.dart';

/// Nhóm góp ý hợp lệ — đối chiếu `categories` trong
/// `backend/src/controllers/parentFeedbackController.js`.
enum FeedbackCategory {
  general,
  health,
  tuition,
  service,
  complaint;

  /// Giá trị lạ từ server được hiển thị là `general` (không gửi ngược lên).
  static FeedbackCategory fromApi(String? value) =>
      FeedbackCategory.values.firstWhere((c) => c.name == value, orElse: () => FeedbackCategory.general);
}

/// Một góp ý của phụ huynh gửi ban quản lý nhà trường.
class ParentFeedback extends Equatable {
  const ParentFeedback({
    required this.id,
    required this.subject,
    required this.message,
    required this.category,
    required this.status,
    this.studentId,
    this.studentName = '',
    this.response = '',
    this.responderName = '',
    this.respondedAt,
    this.createdAt,
  });

  final String id;
  final String subject;
  final String message;
  final FeedbackCategory category;

  /// pending | in_progress | responded | closed (giá trị gốc từ backend).
  final String status;
  final String? studentId;
  final String studentName;
  final String response;
  final String responderName;
  final DateTime? respondedAt;
  final DateTime? createdAt;

  bool get hasResponse => response.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    subject,
    message,
    category,
    status,
    studentId,
    studentName,
    response,
    responderName,
    respondedAt,
    createdAt,
  ];
}

/// Nội dung góp ý mới. Ràng buộc độ dài giống backend để báo lỗi sớm.
class FeedbackDraft extends Equatable {
  const FeedbackDraft({required this.studentId, required this.category, required this.subject, required this.message});

  static const subjectMin = 3;
  static const subjectMax = 160;
  static const messageMin = 10;
  static const messageMax = 3000;

  final String studentId;
  final FeedbackCategory category;
  final String subject;
  final String message;

  static bool isValidSubject(String value) {
    final length = value.trim().length;
    return length >= subjectMin && length <= subjectMax;
  }

  static bool isValidMessage(String value) {
    final length = value.trim().length;
    return length >= messageMin && length <= messageMax;
  }

  bool get isValid => studentId.isNotEmpty && isValidSubject(subject) && isValidMessage(message);

  @override
  List<Object?> get props => [studentId, category, subject, message];
}
