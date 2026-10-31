import 'package:equatable/equatable.dart';

/// Thực thể yêu cầu chỉnh sửa hồ sơ học sinh (`GET / POST /api/student-profile-change-requests`).
class ProfileChangeRequest extends Equatable {
  const ProfileChangeRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.status,
    required this.changes,
    this.reviewNote = '',
    this.createdAt,
    this.reviewedAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String status;
  final Map<String, String> changes;
  final String reviewNote;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  /// Nhãn tiếng Việt tương ứng với trạng thái duyệt của yêu cầu.
  String get statusLabel => switch (status) {
    'approved' => 'Đã duyệt',
    'rejected' => 'Từ chối',
    'cancelled' => 'Đã hủy',
    _ => 'Chờ duyệt',
  };

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    className,
    status,
    changes,
    reviewNote,
    createdAt,
    reviewedAt,
  ];
}
