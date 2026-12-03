import 'package:equatable/equatable.dart';

/// Trạng thái công việc giao từ Ban Giám hiệu (`/reports/principal-tasks`).
enum PrincipalTaskStatus {
  pendingAcceptance,
  inProgress,
  completed,
  needsReview;

  static PrincipalTaskStatus fromApi(String? value) => switch (value) {
    'in_progress' => PrincipalTaskStatus.inProgress,
    'completed' => PrincipalTaskStatus.completed,
    'needs_review' => PrincipalTaskStatus.needsReview,
    _ => PrincipalTaskStatus.pendingAcceptance,
  };

  String get apiValue => switch (this) {
    PrincipalTaskStatus.pendingAcceptance => 'pending_acceptance',
    PrincipalTaskStatus.inProgress => 'in_progress',
    PrincipalTaskStatus.completed => 'completed',
    PrincipalTaskStatus.needsReview => 'needs_review',
  };

  String get label => switch (this) {
    PrincipalTaskStatus.pendingAcceptance => 'Chờ tiếp nhận',
    PrincipalTaskStatus.inProgress => 'Đang xử lý',
    PrincipalTaskStatus.completed => 'Đã hoàn tất',
    PrincipalTaskStatus.needsReview => 'Cần xem lại',
  };
}

/// Mức độ ưu tiên công việc.
enum PrincipalTaskPriority {
  normal,
  high,
  urgent;

  static PrincipalTaskPriority fromApi(String? value) => switch (value) {
    'high' => PrincipalTaskPriority.high,
    'urgent' => PrincipalTaskPriority.urgent,
    _ => PrincipalTaskPriority.normal,
  };

  String get label => switch (this) {
    PrincipalTaskPriority.normal => 'Bình thường',
    PrincipalTaskPriority.high => 'Ưu tiên cao',
    PrincipalTaskPriority.urgent => 'Khẩn cấp',
  };
}

/// Nhân sự nhận việc trong bộ phận (`GET /reports/principal-tasks/staff`).
class DepartmentStaffOption extends Equatable {
  const DepartmentStaffOption({required this.id, required this.name, required this.role});

  final String id;
  final String name;
  final String role;

  @override
  List<Object?> get props => [id, name, role];
}

/// Một mốc lịch sử chuyển trạng thái nhiệm vụ trong `PrincipalTask.history[]`.
class PrincipalTaskHistoryItem extends Equatable {
  const PrincipalTaskHistoryItem({
    required this.action,
    required this.actorName,
    this.actorRole = '',
    this.note = '',
    this.at,
  });

  final String action;
  final String actorName;
  final String actorRole;
  final String note;
  final DateTime? at;

  String get actionLabel => switch (action) {
    'created' => 'Tạo nhiệm vụ',
    'assigned' => 'Phân công',
    'accepted' => 'Tiếp nhận',
    'progress_updated' => 'Cập nhật tiến độ',
    'completed' => 'Hoàn tất',
    'reviewed' => 'Yêu cầu xem lại',
    'reopened' => 'Mở lại',
    _ => action,
  };

  @override
  List<Object?> get props => [action, actorName, actorRole, note, at];
}

/// Công việc do Hiệu trưởng / Ban Giám hiệu giao xuống các bộ phận.
class PrincipalTask extends Equatable {
  const PrincipalTask({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.status,
    required this.priority,
    this.sourceType = 'general',
    this.assignedTo = '',
    this.assignedToName = '',
    this.assignedByName = '',
    this.resultNote = '',
    this.dueDate,
    this.createdAt,
    this.isOverdue = false,
    this.history = const [],
  });

  final String id;
  final String title;
  final String description;
  final String department;
  final PrincipalTaskStatus status;
  final PrincipalTaskPriority priority;
  final String sourceType;
  final String assignedTo;
  final String assignedToName;
  final String assignedByName;
  final String resultNote;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final bool isOverdue;
  final List<PrincipalTaskHistoryItem> history;

  static String departmentLabel(String code) => switch (code) {
    'hr' => 'Nhân sự (HR)',
    'accountant' => 'Kế toán',
    'chef' => 'Bếp / Dinh dưỡng',
    'guard' => 'Bảo vệ cổng',
    'teacher' => 'Giáo viên',
    _ => code,
  };

  static String sourceTypeLabel(String code) => switch (code) {
    'refund' => 'Hoàn học phí',
    'operating_expense' => 'Chi vận hành',
    'leave' => 'Nghỉ phép',
    'payroll' => 'Bảng lương',
    'recruitment' => 'Tuyển dụng',
    'profile_change' => 'Cập nhật hồ sơ',
    'incident' => 'Sự cố',
    'general' => 'Nhiệm vụ chung',
    _ => code,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    department,
    status,
    priority,
    sourceType,
    assignedTo,
    assignedToName,
    assignedByName,
    resultNote,
    dueDate,
    createdAt,
    isOverdue,
    history,
  ];
}
