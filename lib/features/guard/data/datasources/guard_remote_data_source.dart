import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/guard_dashboard.dart';
import '../models/guard_visitor_model.dart';
import '../models/security_incident_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Bảo vệ trực cổng (`guard`).
abstract interface class GuardRemoteDataSource {
  Future<GuardDashboardData> getDashboard({String? date});
  Future<List<GuardVisitorModel>> getVisitors({String? date});
  Future<GuardVisitorModel> createVisitor({
    required String fullName,
    required String purpose,
    required String hostName,
    String phone = '',
    String organization = '',
    String vehiclePlate = '',
    String note = '',
  });
  Future<GuardVisitorModel> checkoutVisitor(String visitorId);
  Future<List<SecurityIncidentModel>> getIncidents({String? status});
  Future<SecurityIncidentModel> createIncident({
    required String category,
    required String severity,
    required String location,
    required String description,
    String actionTaken = '',
  });
}

/// Triển khai [GuardRemoteDataSource] gọi [ApiClient].
class GuardRemoteDataSourceImpl implements GuardRemoteDataSource {
  const GuardRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  Map<String, dynamic> _requireDataMap(dynamic response, String message) {
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is Map<String, dynamic>) return data;
    throw AppException(code: AppErrorCode.server, userMessage: message);
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) =>
      raw is List ? raw.whereType<Map<String, dynamic>>().toList() : const [];

  @override
  Future<GuardDashboardData> getDashboard({String? date}) async {
    final response = await _apiClient.get(
      ApiEndpoints.guardDashboard,
      queryParameters: {if (date != null && date.isNotEmpty) 'date': date},
    );
    final data =
        response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final summary = data['summary'] is Map<String, dynamic>
        ? data['summary'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final visitors = _extractList(
      data['visitorsInside'],
    ).map((e) => GuardVisitorModel.fromJson(e).toEntity()).toList();
    final incidents = _extractList(
      data['incidents'],
    ).map((e) => SecurityIncidentModel.fromJson(e).toEntity()).toList();

    return GuardDashboardData(
      date: (data['date'] ?? date ?? '').toString(),
      visitorsInsideCount:
          (summary['visitorsInside'] as num?)?.toInt() ?? visitors.length,
      openIncidentsCount:
          (summary['openIncidents'] as num?)?.toInt() ?? incidents.length,
      visitorsInside: visitors,
      incidents: incidents,
    );
  }

  @override
  Future<List<GuardVisitorModel>> getVisitors({String? date}) async {
    final response = await _apiClient.get(
      ApiEndpoints.guardVisitors,
      queryParameters: {if (date != null && date.isNotEmpty) 'date': date},
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    return _extractList(raw).map(GuardVisitorModel.fromJson).toList();
  }

  @override
  Future<GuardVisitorModel> createVisitor({
    required String fullName,
    required String purpose,
    required String hostName,
    String phone = '',
    String organization = '',
    String vehiclePlate = '',
    String note = '',
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.guardVisitors,
      data: {
        'fullName': fullName.trim(),
        'purpose': purpose.trim(),
        'hostName': hostName.trim(),
        if (phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (organization.trim().isNotEmpty) 'organization': organization.trim(),
        if (vehiclePlate.trim().isNotEmpty) 'vehiclePlate': vehiclePlate.trim(),
        if (note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return GuardVisitorModel.fromJson(
      _requireDataMap(
        response,
        'Phản hồi ghi nhận khách vào trường không hợp lệ.',
      ),
    );
  }

  @override
  Future<GuardVisitorModel> checkoutVisitor(String visitorId) async {
    final response = await _apiClient.patch(
      ApiEndpoints.guardVisitorCheckOut(visitorId),
    );
    return GuardVisitorModel.fromJson(
      _requireDataMap(
        response,
        'Phản hồi xác nhận khách rời trường không hợp lệ.',
      ),
    );
  }

  @override
  Future<List<SecurityIncidentModel>> getIncidents({String? status}) async {
    final response = await _apiClient.get(
      ApiEndpoints.guardIncidents,
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    return _extractList(raw).map(SecurityIncidentModel.fromJson).toList();
  }

  @override
  Future<SecurityIncidentModel> createIncident({
    required String category,
    required String severity,
    required String location,
    required String description,
    String actionTaken = '',
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.guardIncidents,
      data: {
        'category': category,
        'severity': severity,
        'location': location.trim(),
        'description': description.trim(),
        if (actionTaken.trim().isNotEmpty) 'actionTaken': actionTaken.trim(),
      },
    );
    return SecurityIncidentModel.fromJson(
      _requireDataMap(response, 'Phản hồi báo cáo sự cố an ninh không hợp lệ.'),
    );
  }
}
