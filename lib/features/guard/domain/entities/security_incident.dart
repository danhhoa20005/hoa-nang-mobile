import 'package:equatable/equatable.dart';

/// Thực thể sự cố an ninh & an toàn trường học (`SecurityIncident` — `GET / POST /api/guard/incidents`).
class SecurityIncidentItem extends Equatable {
  const SecurityIncidentItem({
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

  String get severityLabel => switch (severity) {
    'emergency' => 'Khẩn cấp',
    'serious' => 'Nghiêm trọng',
    _ => 'Bình thường',
  };

  String get categoryLabel => switch (category) {
    'unauthorized_person' => 'Người lạ xâm nhập',
    'invalid_picker' => 'Người đón chưa ủy quyền',
    'child_safety' => 'An toàn trẻ em',
    'accident' => 'Tai nạn / va chạm',
    'lost_property' => 'Thất lạc tài sản',
    'equipment' => 'Hư hỏng thiết bị',
    'fire' => 'Phòng cháy chữa cháy',
    'traffic' => 'Ùn tắc cổng trường',
    _ => 'Sự cố khác',
  };

  @override
  List<Object?> get props => [
    id,
    category,
    severity,
    location,
    description,
    actionTaken,
    status,
    incidentDate,
    occurredAt,
  ];
}
