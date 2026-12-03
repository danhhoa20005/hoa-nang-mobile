import 'package:equatable/equatable.dart';

/// Tóm tắt bản lưu báo cáo định kỳ (`GET /reports`).
class SavedReportSummary extends Equatable {
  const SavedReportSummary({
    required this.id,
    required this.reportType,
    required this.period,
    required this.periodValue,
    required this.generatedByName,
    required this.status,
    this.note = '',
    this.generatedAt,
  });

  final String id;
  final String reportType;
  final String period;
  final String periodValue;
  final String generatedByName;
  final String status;
  final String note;
  final DateTime? generatedAt;

  @override
  List<Object?> get props => [id, reportType, period, periodValue, generatedByName, status, note, generatedAt];
}

/// Chi tiết bản lưu báo cáo định kỳ chỉ đọc (`GET /reports/:id`).
class SavedReportDetail extends Equatable {
  const SavedReportDetail({required this.summary, this.metrics = const {}});

  final SavedReportSummary summary;
  final Map<String, String> metrics;

  @override
  List<Object?> get props => [summary, metrics];
}

/// Một thông báo chỉ đạo nội bộ đã gửi (`GET /hr/internal`).
class SentInternalDirective extends Equatable {
  const SentInternalDirective({
    required this.id,
    required this.category,
    required this.priority,
    required this.title,
    required this.message,
    this.targetRoles = const [],
    this.recipientCount = 0,
    this.location = '',
    this.eventAt,
    this.createdAt,
  });

  final String id;
  final String category;
  final String priority;
  final String title;
  final String message;
  final List<String> targetRoles;
  final int recipientCount;
  final String location;
  final DateTime? eventAt;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    category,
    priority,
    title,
    message,
    targetRoles,
    recipientCount,
    location,
    eventAt,
    createdAt,
  ];
}

/// Biên nhận đọc của một thông báo chỉ đạo (`GET /hr/internal/announcements/:id/receipts`).
class DirectiveReceiptsReport extends Equatable {
  const DirectiveReceiptsReport({
    required this.announcementId,
    required this.title,
    required this.total,
    required this.readCount,
    required this.unreadCount,
    required this.readPercent,
    this.recipients = const [],
  });

  final String announcementId;
  final String title;
  final int total;
  final int readCount;
  final int unreadCount;
  final int readPercent;
  final List<DirectiveRecipientReceipt> recipients;

  @override
  List<Object?> get props => [announcementId, title, total, readCount, unreadCount, readPercent, recipients];
}

/// Trạng thái đọc của từng nhân sự nhận chỉ đạo.
class DirectiveRecipientReceipt extends Equatable {
  const DirectiveRecipientReceipt({
    required this.userId,
    required this.fullName,
    required this.role,
    required this.isRead,
    this.readAt,
  });

  final String userId;
  final String fullName;
  final String role;
  final bool isRead;
  final DateTime? readAt;

  @override
  List<Object?> get props => [userId, fullName, role, isRead, readAt];
}
