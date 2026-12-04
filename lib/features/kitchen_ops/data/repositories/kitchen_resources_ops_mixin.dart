import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../mappers/kitchen_inventory_mapper.dart';
import 'kitchen_ops_base.dart';

/// Mixin triển khai API đề xuất bếp, mua sắm, nhà cung cấp và thiết bị bếp.
mixin KitchenResourcesOpsMixin on KitchenOpsBaseRepository {
  Future<Result<List<KitchenRequest>>> getKitchenRequests({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionRequests, cancellation: cancellation);
    return KitchenInventoryMapper.kitchenRequests(body);
  });

  Future<Result<KitchenRequest>> createKitchenRequest({
    required String requestCode,
    required String requestType,
    required String title,
    required List<KitchenRequestItem> items,
    String priority = 'medium',
    String? neededByDateKey,
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionRequests,
      body: {
        'requestCode': requestCode.trim().toUpperCase(),
        'requestType': requestType,
        'title': title.trim(),
        'priority': priority,
        if (neededByDateKey != null && neededByDateKey.isNotEmpty) 'neededByDate': neededByDateKey,
        'items': items
            .map(
              (i) => {
                'name': i.name.trim(),
                'quantity': i.quantity,
                'unit': i.unit.trim(),
                'estimatedCost': i.estimatedCost,
                'notes': i.notes.trim(),
              },
            )
            .toList(growable: false),
      },
    );
    return KitchenInventoryMapper.kitchenRequest(requireDataMap(body));
  });

  Future<Result<List<ProcurementCatalogItem>>> getProcurementItems({Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.procurementItems, cancellation: cancellation);
        return KitchenInventoryMapper.procurementItems(body);
      });

  Future<Result<List<KitchenProcurementRequest>>> getProcurementRequests({Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.procurementRequests, cancellation: cancellation);
        return KitchenInventoryMapper.procurementRequests(body);
      });

  Future<Result<KitchenProcurementRequest>> createProcurementRequest({
    required String category,
    required String reason,
    required List<ProcurementRequestItem> items,
    String urgency = 'normal',
    String? requesterDepartment,
  }) => guardResult(() async {
    final department = requesterDepartment?.trim();
    final body = await api.post(
      ApiEndpoints.procurementRequests,
      body: {
        'category': category,
        'requesterDepartment': (department != null && department.isNotEmpty)
            ? department
            : PureL10n.pKitchDefaultDepartmentKitchen(),
        'urgency': urgency,
        'reason': reason.trim(),
        'items': items
            .map(
              (i) => {
                if (i.itemId != null && i.itemId!.isNotEmpty) 'itemId': i.itemId,
                'itemName': i.itemName.trim(),
                'quantity': i.quantity,
                'unit': i.unit.trim(),
                'estimatedPrice': i.estimatedPrice,
                'note': i.note.trim(),
              },
            )
            .toList(growable: false),
      },
    );
    return KitchenInventoryMapper.procurementRequest(requireDataMap(body));
  });

  Future<Result<List<KitchenSupplier>>> getSuppliers({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionSuppliers, cancellation: cancellation);
    return KitchenInventoryMapper.suppliers(body);
  });

  Future<Result<KitchenSupplier>> createSupplier({
    required String name,
    required String code,
    required String phone,
    String contactPerson = '',
    String email = '',
    String address = '',
    List<String> categories = const [],
    String note = '',
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionSuppliers,
      body: {
        'name': name.trim(),
        'code': code.trim().toUpperCase(),
        'phone': phone.trim(),
        'contactPerson': contactPerson.trim(),
        if (email.trim().isNotEmpty) 'email': email.trim(),
        'address': address.trim(),
        'categories': categories,
        'note': note.trim(),
      },
    );
    return KitchenInventoryMapper.supplier(requireDataMap(body));
  });

  Future<Result<List<KitchenEquipment>>> getEquipments({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionEquipment, cancellation: cancellation);
    return KitchenInventoryMapper.equipments(body);
  });

  Future<Result<KitchenEquipment>> createEquipment({
    required String name,
    required String code,
    required String category,
    String condition = 'good',
    String? location,
    String notes = '',
  }) => guardResult(() async {
    final loc = location?.trim();
    final body = await api.post(
      ApiEndpoints.nutritionEquipment,
      body: {
        'name': name.trim(),
        'code': code.trim().toUpperCase(),
        'category': category,
        'condition': condition,
        'location': (loc != null && loc.isNotEmpty) ? loc : PureL10n.pKitchDefaultMainKitchen(),
        'notes': notes.trim(),
      },
    );
    return KitchenInventoryMapper.equipment(requireDataMap(body));
  });

  Future<Result<KitchenEquipment>> logEquipmentMaintenance({
    required String equipmentId,
    required String description,
    int cost = 0,
    String technician = '',
    String notes = '',
    String? newCondition,
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionEquipmentMaintenance(equipmentId),
      body: {
        'description': description.trim(),
        'cost': cost,
        'technician': technician.trim(),
        'notes': notes.trim(),
        if (newCondition != null && newCondition.isNotEmpty) 'newCondition': newCondition,
      },
    );
    return KitchenInventoryMapper.equipment(requireDataMap(body));
  });
}
