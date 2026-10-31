import '../../domain/entities/guard_dashboard.dart';
import '../../domain/entities/guard_visitor.dart';
import '../../domain/entities/security_incident.dart';
import '../../domain/repositories/guard_repository.dart';
import '../datasources/guard_remote_data_source.dart';

/// Triển khai [GuardRepository] kết nối với [GuardRemoteDataSource].
class GuardRepositoryImpl implements GuardRepository {
  const GuardRepositoryImpl({required this.remoteDataSource});

  final GuardRemoteDataSource remoteDataSource;

  @override
  Future<GuardDashboardData> getDashboard({String? date}) {
    return remoteDataSource.getDashboard(date: date);
  }

  @override
  Future<List<GuardVisitor>> getVisitors({String? date}) async {
    final models = await remoteDataSource.getVisitors(date: date);
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<GuardVisitor> createVisitor({
    required String fullName,
    required String purpose,
    required String hostName,
    String phone = '',
    String organization = '',
    String vehiclePlate = '',
    String note = '',
  }) async {
    final model = await remoteDataSource.createVisitor(
      fullName: fullName,
      purpose: purpose,
      hostName: hostName,
      phone: phone,
      organization: organization,
      vehiclePlate: vehiclePlate,
      note: note,
    );
    return model.toEntity();
  }

  @override
  Future<GuardVisitor> checkoutVisitor(String visitorId) async {
    final model = await remoteDataSource.checkoutVisitor(visitorId);
    return model.toEntity();
  }

  @override
  Future<List<SecurityIncidentItem>> getIncidents({String? status}) async {
    final models = await remoteDataSource.getIncidents(status: status);
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<SecurityIncidentItem> createIncident({
    required String category,
    required String severity,
    required String location,
    required String description,
    String actionTaken = '',
  }) async {
    final model = await remoteDataSource.createIncident(
      category: category,
      severity: severity,
      location: location,
      description: description,
      actionTaken: actionTaken,
    );
    return model.toEntity();
  }
}
