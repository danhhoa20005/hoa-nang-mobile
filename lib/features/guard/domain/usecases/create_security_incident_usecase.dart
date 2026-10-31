import 'package:equatable/equatable.dart';
import '../entities/security_incident.dart';
import '../repositories/guard_repository.dart';

/// Tham số tạo báo cáo sự cố an ninh [CreateSecurityIncidentUseCase].
class CreateSecurityIncidentParams extends Equatable {
  const CreateSecurityIncidentParams({
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    this.actionTaken = '',
  });

  final String category;
  final String severity;
  final String location;
  final String description;
  final String actionTaken;

  @override
  List<Object?> get props => [
    category,
    severity,
    location,
    description,
    actionTaken,
  ];
}

/// Tác vụ nghiệp vụ: Báo cáo sự cố an ninh cổng trường (`POST /api/guard/incidents`).
class CreateSecurityIncidentUseCase {
  const CreateSecurityIncidentUseCase(this._repository);

  final GuardRepository _repository;

  Future<SecurityIncidentItem> call(CreateSecurityIncidentParams params) {
    return _repository.createIncident(
      category: params.category,
      severity: params.severity,
      location: params.location,
      description: params.description,
      actionTaken: params.actionTaken,
    );
  }
}
