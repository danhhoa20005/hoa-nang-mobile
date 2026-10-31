import 'package:equatable/equatable.dart';

/// Thực thể phản hồi riêng của Phụ huynh gửi tới Ban quản lý nhà trường (`GET / POST /api/parent-feedback`).
class ParentFeedbackItem extends Equatable {
  const ParentFeedbackItem({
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

  /// Nhãn tiếng Việt của nhóm phản hồi.
  String get categoryLabel => switch (category) {
    'health' => 'Sức khỏe & dinh dưỡng',
    'tuition' => 'Học phí & khoản thu',
    'service' => 'Dịch vụ chăm sóc',
    'complaint' => 'Khiếu nại / góp ý khẩn',
    _ => 'Góp ý chung',
  };

  /// Nhãn tiếng Việt của trạng thái xử lý phản hồi.
  String get statusLabel => switch (status) {
    'in_progress' => 'Đang xử lý',
    'responded' => 'Đã phản hồi',
    'closed' => 'Đã đóng',
    _ => 'Chờ tiếp nhận',
  };

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    className,
    category,
    subject,
    message,
    status,
    response,
    responderName,
    createdAt,
    respondedAt,
  ];
}
