import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';
import 'guard_handover_entities.dart';
import 'guard_logs_entities.dart';

export 'guard_handover_entities.dart';

/// Mức độ chế độ khẩn cấp tại cổng trường (`GuardEmergencyMode.level`).
enum GuardEmergencyLevel {
  security('security'),
  fire('fire'),
  medical('medical'),
  evacuation('evacuation'),
  lockdown('lockdown');

  const GuardEmergencyLevel(this.apiValue);

  final String apiValue;

  String get label => switch (this) {
    GuardEmergencyLevel.security => PureL10n.pGuardEmergencyLevelSecurity(),
    GuardEmergencyLevel.fire => PureL10n.pGuardEmergencyLevelFire(),
    GuardEmergencyLevel.medical => PureL10n.pGuardEmergencyLevelMedical(),
    GuardEmergencyLevel.evacuation => PureL10n.pGuardEmergencyLevelEvacuation(),
    GuardEmergencyLevel.lockdown => PureL10n.pGuardEmergencyLevelLockdown(),
  };

  static GuardEmergencyLevel fromApi(String? value) => switch (value) {
    'fire' => GuardEmergencyLevel.fire,
    'medical' => GuardEmergencyLevel.medical,
    'evacuation' => GuardEmergencyLevel.evacuation,
    'lockdown' => GuardEmergencyLevel.lockdown,
    _ => GuardEmergencyLevel.security,
  };
}

/// Trạng thái chế độ khẩn cấp đang hoạt động (`GET /guard/emergency-mode`).
///
/// SECURITY: Bảo vệ chỉ được kích hoạt (`POST /guard/emergency-mode`),
/// KHÔNG được kết thúc (`PATCH .../resolve` trả 403 cho `guard`).
class GuardEmergencyMode extends Equatable {
  const GuardEmergencyMode({
    required this.id,
    required this.level,
    required this.title,
    required this.instructions,
    required this.status,
    this.activatedAt,
    this.activatedByName = '',
  });

  final String id;
  final GuardEmergencyLevel level;
  final String title;
  final String instructions;
  final String status;
  final DateTime? activatedAt;
  final String activatedByName;

  bool get isActive => status == 'active';

  @override
  List<Object?> get props => [id, level, title, instructions, status, activatedAt, activatedByName];
}

/// Sự kiện quét khuôn mặt / thẻ từ thời gian thực tại máy chấm công cổng
/// (`GET /timekeeping/live-events`).
class GuardLiveScanEvent extends Equatable {
  const GuardLiveScanEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.tone = 'info',
    this.subjectType = '',
    this.personCode = '',
    this.fullName = '',
    this.className = '',
    this.deviceName = '',
    this.occurredAt,
  });

  final String id;
  final String type;
  final String tone;
  final String title;
  final String message;
  final String subjectType;
  final String personCode;
  final String fullName;
  final String className;
  final String deviceName;
  final DateTime? occurredAt;

  @override
  List<Object?> get props => [
    id,
    type,
    tone,
    title,
    message,
    subjectType,
    personCode,
    fullName,
    className,
    deviceName,
    occurredAt,
  ];
}

/// Tổng quan trực cổng trong ngày (`GET /guard/dashboard` / `/guard/status`).
///
/// NOTE: Backend trả DTO rút gọn cho `guard` (KHÔNG có `studentsInside`,
/// `pendingPickups`, `enrolled/arrived/departed/remaining`). Mọi trường
/// mở rộng đều tùy chọn để tương thích an toàn cả DTO rút gọn lẫn đầy đủ.
class GuardDashboardSummary extends Equatable {
  const GuardDashboardSummary({
    required this.dateKey,
    this.visitorsInsideCount = 0,
    this.openIncidentsCount = 0,
    this.visitorsInside = const [],
    this.incidents = const [],
    this.priorityIncidents = const [],
    this.handovers = const [],
    this.enrolledCount,
    this.arrivedCount,
    this.departedCount,
    this.remainingCount,
  });

  final String dateKey;
  final int visitorsInsideCount;
  final int openIncidentsCount;
  final List<GuardVisitor> visitorsInside;
  final List<GuardIncident> incidents;
  final List<GuardIncident> priorityIncidents;
  final List<GuardShiftHandover> handovers;

  /// Các chỉ số sĩ số tổng — backend lược bỏ (`null`) đối với vai trò `guard`.
  final int? enrolledCount;
  final int? arrivedCount;
  final int? departedCount;
  final int? remainingCount;

  int get pendingHandoversCount => handovers.where((h) => h.isPending).length;

  @override
  List<Object?> get props => [
    dateKey,
    visitorsInsideCount,
    openIncidentsCount,
    visitorsInside,
    incidents,
    priorityIncidents,
    handovers,
    enrolledCount,
    arrivedCount,
    departedCount,
    remainingCount,
  ];
}
