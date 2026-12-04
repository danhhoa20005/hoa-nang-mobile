import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_logs_entities.dart';

/// Mapper DTO cho sổ khách ra vào, giao hàng nhà cung cấp và sự cố an ninh.
abstract final class GuardLogsMapper {
  static GuardVisitor visitor(JsonMap json) => GuardVisitor(
    id: json.id('_id') ?? json.strOr('id'),
    fullName: json.strOr('fullName'),
    phone: json.strOr('phone'),
    organization: json.strOr('organization'),
    purpose: json.strOr('purpose'),
    hostName: json.strOr('hostName'),
    allowedArea: json.strOr('allowedArea'),
    identityLast4: json.strOr('identityLast4'),
    vehiclePlate: json.strOr('vehiclePlate'),
    badgeNumber: json.strOr('badgeNumber'),
    visitDate: json.strOr('visitDate'),
    status: json.strOr('status', 'inside'),
    note: json.strOr('note'),
    checkInAt: json.dateTime('checkInAt'),
    checkOutAt: json.dateTime('checkOutAt'),
    recordedByName: json.strOr('recordedByName'),
    checkedOutByName: json.strOr('checkedOutByName'),
  );

  static GuardExpectedOrder expectedOrder(JsonMap json) {
    final items = json.objList('items');
    final summary = items
        .map((it) {
          final name = it.strOr('itemName').isNotEmpty ? it.strOr('itemName') : it.strOr('name');
          final qty = it.str('quantity') ?? it.str('qty') ?? '';
          final unit = it.strOr('unit');
          if (name.isEmpty) return '';
          final suffix = qty.isEmpty ? '' : ' × $qty${unit.isEmpty ? '' : ' $unit'}';
          return '$name$suffix';
        })
        .where((s) => s.isNotEmpty)
        .join(', ');

    return GuardExpectedOrder(
      id: json.id('_id') ?? json.strOr('id'),
      orderCode: json.strOr('orderCode'),
      supplierName: json.strOr('supplierName'),
      expectedDelivery: json.dateTime('expectedDelivery'),
      itemsSummary: summary,
    );
  }

  static GuardSupplierDelivery delivery(JsonMap json) => GuardSupplierDelivery(
    id: json.id('_id') ?? json.strOr('id'),
    deliveryDate: json.strOr('deliveryDate'),
    purchaseOrderId: json.id('purchaseOrderId') ?? '',
    orderCode: json.strOr('orderCode'),
    supplierName: json.strOr('supplierName'),
    driverName: json.strOr('driverName'),
    phone: json.strOr('phone'),
    vehiclePlate: json.strOr('vehiclePlate'),
    itemsDescription: json.strOr('itemsDescription'),
    recipientName: json.strOr('recipientName'),
    allowedArea: json.strOr('allowedArea', PureL10n.pGuardDefaultDeliveryArea()),
    status: json.strOr('status', 'inside'),
    note: json.strOr('note'),
    checkInAt: json.dateTime('checkInAt'),
    checkOutAt: json.dateTime('checkOutAt'),
    recordedByName: json.strOr('recordedByName'),
    checkedOutByName: json.strOr('checkedOutByName'),
  );

  static GuardIncident incident(JsonMap json) => GuardIncident(
    id: json.id('_id') ?? json.strOr('id'),
    incidentDate: json.strOr('incidentDate'),
    category: json.strOr('category', 'other'),
    severity: json.strOr('severity', 'normal'),
    location: json.strOr('location'),
    description: json.strOr('description'),
    actionTaken: json.strOr('actionTaken'),
    studentName: json.strOr('studentName'),
    occurredAt: json.dateTime('occurredAt'),
    reportedAt: json.dateTime('createdAt') ?? json.dateTime('occurredAt'),
    status: json.strOr('status', 'open'),
    reportedByName: json.strOr('reportedByName'),
    resolutionNote: json.strOr('resolutionNote'),
    acknowledgedAt: json.dateTime('acknowledgedAt'),
    acknowledgedByName: json.strOr('acknowledgedByName'),
    managementNotes: json
        .objList('managementNotes')
        .map(
          (n) => GuardManagementNote(
            authorName: n.strOr('authorName'),
            authorRole: n.strOr('authorRole'),
            note: n.strOr('note'),
            createdAt: n.dateTime('createdAt'),
          ),
        )
        .toList(growable: false),
  );
}
