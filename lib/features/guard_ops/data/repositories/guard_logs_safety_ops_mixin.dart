import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../mappers/guard_dashboard_mapper.dart';
import '../mappers/guard_logs_mapper.dart';
import 'guard_ops_base.dart';

/// Các thao tác tổng quan trực cổng, sổ khách, giao nhận hàng, sự cố an ninh,
/// bàn giao ca trực và kích hoạt chế độ khẩn cấp của `GuardOpsRepository`.
mixin GuardLogsSafetyOpsMixin on GuardOpsBaseRepository {
  Future<Result<GuardEmergencyMode?>> getEmergencyMode({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.guardEmergencyMode, cancellation: cancellation);
    final map = requireMap(body);
    return GuardDashboardMapper.emergencyMode(map['data']);
  });

  Future<Result<GuardEmergencyMode>> activateEmergencyMode(ActivateGuardEmergencyParams params) =>
      guardResult(() async {
        final body = await api.post(
          ApiEndpoints.guardEmergencyMode,
          body: {
            'level': params.level.apiValue,
            'title': params.title.trim(),
            'instructions': params.instructions.trim(),
          },
        );
        final parsed = GuardDashboardMapper.emergencyMode(requireDataMap(body));
        return parsed ??
            GuardEmergencyMode(
              id: '',
              level: params.level,
              title: params.title.trim(),
              instructions: params.instructions.trim(),
              status: 'active',
            );
      });

  Future<Result<GuardDashboardSummary>> getDashboard({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.guardDashboard, query: {'date': dateKey}, cancellation: cancellation);
        return GuardDashboardMapper.dashboard(requireDataMap(body));
      });

  Future<Result<List<GuardLiveScanEvent>>> getLiveScanEvents({int limit = 12, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(
          ApiEndpoints.timekeepingLiveEvents,
          query: {'limit': limit},
          cancellation: cancellation,
        );
        return readList(body).map(GuardDashboardMapper.liveScanEvent).toList(growable: false);
      });

  Future<Result<List<GuardVisitor>>> getVisitors({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.guardVisitors, query: {'date': dateKey}, cancellation: cancellation);
        return readList(body).map(GuardLogsMapper.visitor).toList(growable: false);
      });

  Future<Result<GuardVisitor>> createVisitor(CreateGuardVisitorParams params) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.guardVisitors,
      body: {
        'fullName': params.fullName.trim(),
        'phone': params.phone.trim(),
        'organization': params.organization.trim(),
        'purpose': params.purpose.trim(),
        'hostName': params.hostName.trim(),
        'allowedArea': params.allowedArea.trim(),
        'identityLast4': params.identityLast4.trim(),
        'vehiclePlate': params.vehiclePlate.trim().toUpperCase(),
        'badgeNumber': params.badgeNumber.trim().toUpperCase(),
        'note': params.note.trim(),
        'clientEventId': nextClientEventId('visitor'),
        'occurredAt': nowIsoUtc(),
      },
    );
    return GuardLogsMapper.visitor(requireDataMap(body));
  });

  Future<Result<GuardVisitor>> checkoutVisitor(String visitorId) => guardResult(() async {
    final body = await api.patch(ApiEndpoints.guardVisitorCheckOut(visitorId));
    return GuardLogsMapper.visitor(requireDataMap(body));
  });

  Future<Result<List<GuardExpectedOrder>>> getExpectedOrders({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.guardDeliveriesExpectedOrders, cancellation: cancellation);
    return readList(body).map(GuardLogsMapper.expectedOrder).toList(growable: false);
  });

  Future<Result<List<GuardSupplierDelivery>>> getDeliveries({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.guardDeliveries, query: {'date': dateKey}, cancellation: cancellation);
        return readList(body).map(GuardLogsMapper.delivery).toList(growable: false);
      });

  Future<Result<GuardSupplierDelivery>> createDelivery(CreateGuardDeliveryParams params) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.guardDeliveries,
      body: {
        'purchaseOrderId': params.purchaseOrderId.trim().isEmpty ? null : params.purchaseOrderId.trim(),
        'supplierName': params.supplierName.trim(),
        'driverName': params.driverName.trim(),
        'phone': params.phone.trim(),
        'vehiclePlate': params.vehiclePlate.trim().toUpperCase(),
        'itemsDescription': params.itemsDescription.trim(),
        'recipientName': params.recipientName.trim(),
        'allowedArea': params.allowedArea.trim().isEmpty
            ? PureL10n.pGuardDefaultDeliveryArea()
            : params.allowedArea.trim(),
        'note': params.note.trim(),
        'clientEventId': nextClientEventId('delivery'),
        'occurredAt': nowIsoUtc(),
      },
    );
    return GuardLogsMapper.delivery(requireDataMap(body));
  });

  Future<Result<GuardSupplierDelivery>> checkoutDelivery(String deliveryId) => guardResult(() async {
    final body = await api.patch(ApiEndpoints.guardDeliveryCheckOut(deliveryId));
    return GuardLogsMapper.delivery(requireDataMap(body));
  });

  Future<Result<List<GuardIncident>>> getIncidents({String? status, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.guardIncidents, query: {'status': status}, cancellation: cancellation);
        return readList(body).map(GuardLogsMapper.incident).toList(growable: false);
      });

  Future<Result<GuardIncident>> createIncident(CreateGuardIncidentParams params) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.guardIncidents,
      body: {
        'category': params.category,
        'severity': params.severity,
        'location': params.location.trim(),
        'description': params.description.trim(),
        'actionTaken': params.actionTaken.trim(),
        'studentId': params.studentId.trim().isEmpty ? null : params.studentId.trim(),
        'clientEventId': nextClientEventId('incident'),
        'occurredAt': nowIsoUtc(),
      },
    );
    return GuardLogsMapper.incident(requireDataMap(body));
  });

  Future<Result<GuardIncident>> updateIncidentStatus({
    required String incidentId,
    required GuardIncidentUpdateStatus status,
    String resolutionNote = '',
  }) => guardResult(() async {
    final body = await api.patch(
      ApiEndpoints.guardIncident(incidentId),
      body: {'status': status.apiValue, 'resolutionNote': resolutionNote.trim()},
    );
    return GuardLogsMapper.incident(requireDataMap(body));
  });

  Future<Result<List<GuardShiftHandover>>> getHandovers({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.guardHandovers, query: {'date': dateKey}, cancellation: cancellation);
        return readList(body).map(GuardDashboardMapper.handover).toList(growable: false);
      });

  Future<Result<List<GuardReceiver>>> getReceivers({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.guardReceivers, cancellation: cancellation);
    return readList(body).map(GuardDashboardMapper.receiver).toList(growable: false);
  });

  Future<Result<GuardShiftHandover>> createHandover(CreateGuardHandoverParams params) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.guardHandovers,
      body: {
        'shiftName': params.shiftName.apiValue,
        'receiverId': params.receiverId,
        'keysAndEquipment': params.keysAndEquipment.trim(),
        'notes': params.notes.trim(),
      },
    );
    return GuardDashboardMapper.handover(requireDataMap(body));
  });

  Future<Result<GuardShiftHandover>> acceptHandover({required String handoverId, String acceptanceNote = ''}) =>
      guardResult(() async {
        final body = await api.patch(
          ApiEndpoints.guardHandoverAccept(handoverId),
          body: {'acceptanceNote': acceptanceNote.trim()},
        );
        return GuardDashboardMapper.handover(requireDataMap(body));
      });
}
