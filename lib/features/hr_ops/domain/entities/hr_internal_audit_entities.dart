import 'package:equatable/equatable.dart';

/// Thông báo nội bộ đã gửi (`GET /hr/internal` → `announcements`).
class HrInternalAnnouncement extends Equatable {
  const HrInternalAnnouncement({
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

/// Bảng công tháng đã phát hành cho nhân sự xác nhận (`GET /hr/internal` → `timesheets`).
class HrMonthlyTimesheet extends Equatable {
  const HrMonthlyTimesheet({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.employeeCode,
    required this.period,
    required this.totalWorkdays,
    required this.status,
    this.employeeNote = '',
    this.revision = 1,
    this.publishedAt,
  });

  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeCode;
  final String period;
  final double totalWorkdays;
  final String status;
  final String employeeNote;
  final int revision;
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeName,
    employeeCode,
    period,
    totalWorkdays,
    status,
    employeeNote,
    revision,
    publishedAt,
  ];
}

/// Nhân sự đang hoạt động có thể nhận bảng công/thông báo (`GET /hr/internal` → `employees`).
class HrActiveStaffRef extends Equatable {
  const HrActiveStaffRef({
    required this.employeeId,
    required this.employeeCode,
    required this.fullName,
    required this.position,
    this.role = '',
  });

  final String employeeId;
  final String employeeCode;
  final String fullName;
  final String position;
  final String role;

  @override
  List<Object?> get props => [employeeId, employeeCode, fullName, position, role];
}

/// Toàn bộ dữ liệu truyền thông nội bộ & bảng công (`GET /hr/internal`).
class HrInternalOverview extends Equatable {
  const HrInternalOverview({
    this.announcements = const [],
    this.timesheets = const [],
    this.activeEmployees = const [],
  });

  final List<HrInternalAnnouncement> announcements;
  final List<HrMonthlyTimesheet> timesheets;
  final List<HrActiveStaffRef> activeEmployees;

  @override
  List<Object?> get props => [announcements, timesheets, activeEmployees];
}

/// Dữ liệu gửi thông báo nội bộ (`POST /hr/internal/announcements`).
class InternalAnnouncementInput extends Equatable {
  const InternalAnnouncementInput({
    required this.category,
    required this.priority,
    required this.title,
    required this.message,
    this.roles = const [],
    this.employeeIds = const [],
    this.location = '',
    this.eventAt,
    this.requestId,
  });

  final String category;
  final String priority;
  final String title;
  final String message;
  final List<String> roles;
  final List<String> employeeIds;
  final String location;
  final DateTime? eventAt;
  final String? requestId;

  @override
  List<Object?> get props => [category, priority, title, message, roles, employeeIds, location, eventAt, requestId];
}

/// Tùy chọn lọc danh mục nhật ký kiểm toán HR (`GET /hr/audit/options`).
class HrAuditCategoryOption extends Equatable {
  const HrAuditCategoryOption({required this.value, required this.label});

  final String value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}

/// Một bản ghi nhật ký kiểm toán HR (`GET /hr/audit`).
class HrAuditEntry extends Equatable {
  const HrAuditEntry({
    required this.id,
    required this.source,
    required this.category,
    required this.operation,
    required this.action,
    required this.actorName,
    required this.actorRole,
    this.targetType = '',
    this.targetLabel = '',
    this.reason = '',
    this.result = '',
    this.changes = const [],
    this.occurredAt,
  });

  final String id;
  final String source;
  final String category;
  final String operation;
  final String action;
  final String actorName;
  final String actorRole;
  final String targetType;
  final String targetLabel;
  final String reason;
  final String result;
  final List<String> changes;
  final DateTime? occurredAt;

  @override
  List<Object?> get props => [
    id,
    source,
    category,
    operation,
    action,
    actorName,
    actorRole,
    targetType,
    targetLabel,
    reason,
    result,
    changes,
    occurredAt,
  ];
}

/// Trang kết quả nhật ký kiểm toán HR (`GET /hr/audit`).
class HrAuditPage extends Equatable {
  const HrAuditPage({required this.total, required this.page, required this.pageSize, this.rows = const []});

  final int total;
  final int page;
  final int pageSize;
  final List<HrAuditEntry> rows;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [total, page, pageSize, rows];
}
