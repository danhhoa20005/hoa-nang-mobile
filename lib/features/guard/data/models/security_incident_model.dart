import '../../domain/entities/security_incident.dart';

/// Mô hình dữ liệu giải mã JSON của sự cố an ninh (`SecurityIncident`).
class SecurityIncidentModel {
  const SecurityIncidentModel({
    required this.id,
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    required this.status,
    required this.incidentDate,
    this.actionTaken = '',
    this.occurredAt,
  });

  final String id;
  final String category;
  final String severity;
  final String location;
  final String description;
  final String actionTaken;
  final String status;
  final String incidentDate;
  final DateTime? occurredAt;

  factory SecurityIncidentModel.fromJson(Map<String, dynamic> json) {
    return SecurityIncidentModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      category: (json['category'] ?? 'other').toString(),
      severity: (json['severity'] ?? 'normal').toString(),
      location: (json['location'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      actionTaken: (json['actionTaken'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
      incidentDate: (json['incidentDate'] ?? '').toString(),
      occurredAt: json['occurredAt'] != null
          ? DateTime.tryParse(json['occurredAt'].toString())
          : null,
    );
  }

  SecurityIncidentItem toEntity() {
    return SecurityIncidentItem(
      id: id,
      category: category,
      severity: severity,
      location: location,
      description: description,
      actionTaken: actionTaken,
      status: status,
      incidentDate: incidentDate,
      occurredAt: occurredAt,
    );
  }
}
