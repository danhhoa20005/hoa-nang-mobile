import 'package:equatable/equatable.dart';

/// Tổng quan trực cổng trực tiếp cho Ban Giám hiệu (`GET /guard/dashboard`).
class GuardLiveDashboard extends Equatable {
  const GuardLiveDashboard({
    required this.date,
    required this.enrolled,
    required this.arrived,
    required this.departed,
    required this.remaining,
    required this.pickupPending,
    required this.pickupCompleted,
    required this.visitorsInside,
    required this.openIncidents,
  });

  final String date;
  final int enrolled;
  final int arrived;
  final int departed;
  final int remaining;
  final int pickupPending;
  final int pickupCompleted;
  final int visitorsInside;
  final int openIncidents;

  @override
  List<Object?> get props => [
    date,
    enrolled,
    arrived,
    departed,
    remaining,
    pickupPending,
    pickupCompleted,
    visitorsInside,
    openIncidents,
  ];
}

/// Một dòng chỉ đạo quản lý gắn vào sự cố an ninh (`PATCH /guard/incidents/:id/management-instruction`).
class IncidentManagementNote extends Equatable {
  const IncidentManagementNote({
    required this.authorName,
    required this.authorRole,
    required this.note,
    this.createdAt,
  });

  final String authorName;
  final String authorRole;
  final String note;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [authorName, authorRole, note, createdAt];
}

/// Sự cố an ninh cổng trường (`GET /guard/incidents`).
class SecurityIncidentItem extends Equatable {
  const SecurityIncidentItem({
    required this.id,
    required this.incidentDate,
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    required this.status,
    required this.reportedByName,
    this.occurredAt,
    this.actionTaken = '',
    this.studentName = '',
    this.acknowledgedAt,
    this.acknowledgedByName = '',
    this.resolvedAt,
    this.resolvedByName = '',
    this.resolutionNote = '',
    this.managementNotes = const [],
    this.createdAt,
  });

  final String id;
  final String incidentDate;
  final String category;
  final String severity;
  final String location;
  final String description;
  final String status;
  final String reportedByName;
  final DateTime? occurredAt;
  final String actionTaken;
  final String studentName;
  final DateTime? acknowledgedAt;
  final String acknowledgedByName;
  final DateTime? resolvedAt;
  final String resolvedByName;
  final String resolutionNote;
  final List<IncidentManagementNote> managementNotes;
  final DateTime? createdAt;

  bool get needsAcknowledgement =>
      status != 'closed' && (severity == 'serious' || severity == 'emergency') && acknowledgedAt == null;

  bool get canClose => status != 'closed' && !needsAcknowledgement;

  @override
  List<Object?> get props => [
    id,
    incidentDate,
    category,
    severity,
    location,
    description,
    status,
    reportedByName,
    occurredAt,
    actionTaken,
    studentName,
    acknowledgedAt,
    acknowledgedByName,
    resolvedAt,
    resolvedByName,
    resolutionNote,
    managementNotes,
    createdAt,
  ];
}
