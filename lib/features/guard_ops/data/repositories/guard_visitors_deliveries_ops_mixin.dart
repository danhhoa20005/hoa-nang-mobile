import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../mappers/guard_logs_mapper.dart';
import 'guard_ops_base.dart';

/// Mixin triển khai sổ khách ra vào và giao nhận hàng nhà cung cấp của `GuardOpsRepository`.
mixin GuardVisitorsDeliveriesOpsMixin on GuardOpsBaseRepository {
  Future<Result<List<GuardVisitor>>> getVisitors({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardVisitors, query: {'date': dateKey}, cancellation: cancellation);
      return readList(body).map(GuardLogsMapper.visitor).toList(growable: false);
    });
  }

  Future<Result<GuardVisitor>> createVisitor(CreateGuardVisitorParams params) {
    return guardResult(() async {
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
  }

  Future<Result<GuardVisitor>> checkoutVisitor(String visitorId) {
    return guardResult(() async {
      final body = await api.patch(ApiEndpoints.guardVisitorCheckOut(visitorId));
      return GuardLogsMapper.visitor(requireDataMap(body));
    });
  }

  Future<Result<List<GuardExpectedOrder>>> getExpectedOrders({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardDeliveriesExpectedOrders, cancellation: cancellation);
      return readList(body).map(GuardLogsMapper.expectedOrder).toList(growable: false);
    });
  }

  Future<Result<List<GuardSupplierDelivery>>> getDeliveries({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardDeliveries, query: {'date': dateKey}, cancellation: cancellation);
      return readList(body).map(GuardLogsMapper.delivery).toList(growable: false);
    });
  }

  Future<Result<GuardSupplierDelivery>> createDelivery(CreateGuardDeliveryParams params) {
    return guardResult(() async {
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
  }

  Future<Result<GuardSupplierDelivery>> checkoutDelivery(String deliveryId) {
    return guardResult(() async {
      final body = await api.patch(ApiEndpoints.guardDeliveryCheckOut(deliveryId));
      return GuardLogsMapper.delivery(requireDataMap(body));
    });
  }
}
