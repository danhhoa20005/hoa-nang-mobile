import '../entities/security_incident.dart';
import '../repositories/guard_repository.dart';

/// Tác vụ nghiệp vụ: Tải danh sách sự cố an ninh (`GET /api/guard/incidents`).
class GetSecurityIncidentsUseCase {
  const GetSecurityIncidentsUseCase(this._repository);

  final GuardRepository _repository;

  Future<List<SecurityIncidentItem>> call({String? status}) {
    return _repository.getIncidents(status: status);
  }
}
