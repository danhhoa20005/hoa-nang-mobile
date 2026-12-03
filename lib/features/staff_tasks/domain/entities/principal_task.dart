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

/// Công việc do Hiệu trưởng / Ban Giám hiệu giao xuống các bộ phận.
class PrincipalTask extends Equatable {
  const PrincipalTask({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.status,
    required this.priority,
    this.assignedTo = '',
    this.assignedToName = '',
    this.assignedByName = '',
    this.resultNote = '',
    this.dueDate,
    this.createdAt,
    this.isOverdue = false,
  });

  final String id;
  final String title;
  final String description;
  final String department;
  final PrincipalTaskStatus status;
  final PrincipalTaskPriority priority;
  final String assignedTo;
  final String assignedToName;
  final String assignedByName;
  final String resultNote;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final bool isOverdue;

  static String departmentLabel(String code) => switch (code) {
    'hr' => 'Nhân sự (HR)',
    'accountant' => 'Kế toán',
    'chef' => 'Bếp / Dinh dưỡng',
    'guard' => 'Bảo vệ cổng',
    'teacher' => 'Giáo viên',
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
    assignedTo,
    assignedToName,
    assignedByName,
    resultNote,
    dueDate,
    createdAt,
    isOverdue,
  ];
}
