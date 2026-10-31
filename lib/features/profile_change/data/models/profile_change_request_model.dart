import '../../domain/entities/profile_change_request.dart';

/// Mô hình dữ liệu giải mã JSON của yêu cầu chỉnh sửa hồ sơ (`StudentProfileChangeRequest`).
class ProfileChangeRequestModel {
  const ProfileChangeRequestModel({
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

  factory ProfileChangeRequestModel.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'];
    final parsedChanges = <String, String>{};
    if (rawChanges is Map) {
      for (final entry in rawChanges.entries) {
        if (entry.value != null && entry.value.toString().trim().isNotEmpty) {
          parsedChanges[entry.key.toString()] = entry.value.toString().trim();
        }
      }
    }

    return ProfileChangeRequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentId: (json['studentId'] ?? '').toString(),
      studentName: (json['studentName'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      changes: parsedChanges,
      reviewNote: (json['reviewNote'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.tryParse(json['reviewedAt'].toString())
          : null,
    );
  }

  ProfileChangeRequest toEntity() {
    return ProfileChangeRequest(
      id: id,
      studentId: studentId,
      studentName: studentName,
      className: className,
      status: status,
      changes: changes,
      reviewNote: reviewNote,
      createdAt: createdAt,
      reviewedAt: reviewedAt,
    );
  }
}
