import '../entities/guard_dashboard.dart';
import '../entities/guard_visitor.dart';
import '../entities/security_incident.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Bảo vệ trực cổng (`guard` — `P2-01`).
abstract interface class GuardRepository {
  /// Tải tổng quan trực cổng theo ngày (`GET /api/guard/dashboard`).
  Future<GuardDashboardData> getDashboard({String? date});

  /// Tải danh sách khách ra vào cổng (`GET /api/guard/visitors`).
  Future<List<GuardVisitor>> getVisitors({String? date});

  /// Ghi nhận khách vào trường (`POST /api/guard/visitors`).
  Future<GuardVisitor> createVisitor({
    required String fullName,
    required String purpose,
    required String hostName,
    String phone = '',
    String organization = '',
    String vehiclePlate = '',
    String note = '',
  });

  /// Xác nhận khách rời trường (`PATCH /api/guard/visitors/:id/check-out`).
  Future<GuardVisitor> checkoutVisitor(String visitorId);

  /// Tải danh sách sự cố an ninh (`GET /api/guard/incidents`).
  Future<List<SecurityIncidentItem>> getIncidents({String? status});

  /// Báo cáo sự cố an ninh mới (`POST /api/guard/incidents`).
  Future<SecurityIncidentItem> createIncident({
    required String category,
    required String severity,
    required String location,
    required String description,
    String actionTaken = '',
  });
}
