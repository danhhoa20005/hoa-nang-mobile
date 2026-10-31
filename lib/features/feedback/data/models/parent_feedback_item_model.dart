import '../../domain/entities/parent_feedback_item.dart';

/// Mô hình dữ liệu giải mã JSON của phản hồi Phụ huynh (`ParentFeedback`).
class ParentFeedbackItemModel {
  const ParentFeedbackItemModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    this.response = '',
    this.responderName = '',
    this.createdAt,
    this.respondedAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String category;
  final String subject;
  final String message;
  final String status;
  final String response;
  final String responderName;
  final DateTime? createdAt;
  final DateTime? respondedAt;

  factory ParentFeedbackItemModel.fromJson(Map<String, dynamic> json) {
    return ParentFeedbackItemModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentId: (json['studentId'] ?? '').toString(),
      studentName: (json['studentName'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      category: (json['category'] ?? 'general').toString(),
      subject: (json['subject'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      response: (json['response'] ?? '').toString(),
      responderName: (json['responderName'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      respondedAt: json['respondedAt'] != null
          ? DateTime.tryParse(json['respondedAt'].toString())
          : null,
    );
  }

  ParentFeedbackItem toEntity() {
    return ParentFeedbackItem(
      id: id,
      studentId: studentId,
      studentName: studentName,
      className: className,
      category: category,
      subject: subject,
      message: message,
      status: status,
      response: response,
      responderName: responderName,
      createdAt: createdAt,
      respondedAt: respondedAt,
    );
  }
}
