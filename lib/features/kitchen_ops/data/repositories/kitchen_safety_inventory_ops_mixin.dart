import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../mappers/kitchen_inventory_mapper.dart';
import '../mappers/kitchen_safety_mapper.dart';
import 'kitchen_ops_base.dart';

/// Mixin triển khai API ATTP 3 bước, Lưu mẫu 24h và Kho thực phẩm FEFO.
mixin KitchenSafetyInventoryOpsMixin on KitchenOpsBaseRepository {
  Future<Result<KitchenSafetyDayReport>> getSafetyDay({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(
          ApiEndpoints.nutritionSafetyDay,
          query: {'date': dateKey},
          cancellation: cancellation,
        );
        return KitchenSafetyMapper.safetyDay(body);
      });

  /// Chỉ đọc lịch sử sổ kiểm thực 3 bước (`GET /nutrition/food-inspections`). Không bao giờ gọi POST (410).
  Future<Result<List<KitchenFoodInspection>>> getFoodInspections({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionFoodInspections, cancellation: cancellation);
    return KitchenSafetyMapper.inspections(body);
  });

  Future<Result<KitchenFoodInspection>> recordSafetyStep({
    required String dateKey,
    required KitchenMealSlot mealType,
    required int step,
    required Map<String, Object?> checks,
    String note = '',
  }) => guardResult(() async {
    final body = await api.put(
      ApiEndpoints.nutritionSafetyStep(mealType.apiValue, step),
      body: {'date': dateKey, 'checks': checks, 'note': note.trim()},
    );
    return KitchenSafetyMapper.inspection(requireDataMap(body));
  });

  Future<Result<List<KitchenFoodSample>>> getFoodSamples({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionFoodSamples, cancellation: cancellation);
    return KitchenSafetyMapper.foodSamples(body);
  });

  Future<Result<KitchenFoodSample>> createFoodSample({
    required String sampleCode,
    required String mealDateKey,
    required KitchenMealSlot mealType,
    required String dishName,
    String? dishCategory,
    required double sampleWeightGram,
    String sampleUnit = 'g',
    required double storageTemperature,
    required String storageFridge,
    String notes = '',
  }) => guardResult(() async {
    final category = dishCategory?.trim();
    final body = await api.post(
      ApiEndpoints.nutritionFoodSamples,
      body: {
        'sampleCode': sampleCode.trim().toUpperCase(),
        'mealDate': mealDateKey,
        'mealType': mealType.apiValue,
        'dishName': dishName.trim(),
        'dishCategory': (category != null && category.isNotEmpty) ? category : PureL10n.pKitchDefaultMainDish(),
        'sampleWeightGram': sampleWeightGram,
        'sampleUnit': sampleUnit,
        'storageTemperature': storageTemperature,
        'storageFridge': storageFridge.trim(),
        'notes': notes.trim(),
      },
    );
    return KitchenSafetyMapper.foodSample(requireDataMap(body));
  });

  Future<Result<KitchenFoodSample>> disposeFoodSample({
    required String sampleId,
    required String status,
    String notes = '',
  }) => guardResult(() async {
    final body = await api.put(
      ApiEndpoints.nutritionFoodSampleDispose(sampleId),
      body: {'status': status, 'notes': notes.trim()},
    );
    return KitchenSafetyMapper.foodSample(requireDataMap(body));
  });

  Future<Result<List<KitchenIngredient>>> getIngredients({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionIngredients, cancellation: cancellation);
    return KitchenInventoryMapper.ingredients(body);
  });

  Future<Result<KitchenIngredient>> createIngredient({
    required String name,
    required String category,
    required String unit,
    double minStockAlert = 5,
    String description = '',
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionIngredients,
      body: {
        'name': name.trim(),
        'category': category,
        'unit': unit,
        'minStockAlert': minStockAlert,
        'description': description.trim(),
      },
    );
    return KitchenInventoryMapper.ingredient(requireDataMap(body));
  });

  Future<Result<List<KitchenInventoryLot>>> getInventory({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionInventory, cancellation: cancellation);
    return KitchenInventoryMapper.inventoryLots(body);
  });

  Future<Result<KitchenInventoryAlerts>> getInventoryAlerts({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.nutritionInventoryAlerts, cancellation: cancellation);
    return KitchenInventoryMapper.inventoryAlerts(body);
  });

  Future<Result<List<KitchenInventoryTransaction>>> getInventoryTransactions({
    String? type,
    String? startDate,
    String? endDate,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final query = <String, Object?>{
      if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
      if (startDate != null && startDate.trim().isNotEmpty) 'startDate': startDate.trim(),
      if (endDate != null && endDate.trim().isNotEmpty) 'endDate': endDate.trim(),
    };
    final body = await api.get(
      ApiEndpoints.nutritionInventoryTransactions,
      query: query.isEmpty ? null : query,
      cancellation: cancellation,
    );
    return KitchenInventoryMapper.transactions(body);
  });

  Future<Result<KitchenInventoryLot>> importInventory({
    required String ingredientId,
    required double quantity,
    required String unit,
    required int costPerUnit,
    required String expiryDateKey,
    required String supplierName,
    required String storageLocation,
    String? supplierId,
    String? batchNumber,
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionInventoryImport,
      body: {
        'ingredientId': ingredientId,
        'quantity': quantity,
        'unit': unit,
        'costPerUnit': costPerUnit,
        'expiryDate': expiryDateKey,
        'supplierName': supplierName.trim(),
        'storageLocation': storageLocation.trim(),
        if (supplierId != null && supplierId.isNotEmpty) 'supplierId': supplierId,
        if (batchNumber != null && batchNumber.trim().isNotEmpty) 'batchNumber': batchNumber.trim(),
      },
    );
    return KitchenInventoryMapper.inventoryLot(requireDataMap(body));
  });

  Future<Result<KitchenInventoryTransaction>> exportInventoryFefo({
    required String ingredientId,
    required double quantity,
    required String mealDateKey,
    String mealType = 'lunch',
    String reason = '',
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionInventoryExport,
      body: {
        'ingredientId': ingredientId,
        'quantity': quantity,
        'mealDate': mealDateKey,
        'mealType': mealType,
        'reason': reason.trim(),
      },
    );
    return KitchenInventoryMapper.transaction(requireDataMap(body));
  });

  Future<Result<KitchenInventoryLot>> returnInventoryLot({
    required String lotId,
    required double quantity,
    required String sourceExportTransactionId,
    String reason = '',
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionInventoryReturn(lotId),
      body: {
        'quantity': quantity,
        'rawAndSafe': true,
        'sourceExportTransactionId': sourceExportTransactionId,
        'reason': reason.trim(),
      },
    );
    return KitchenInventoryMapper.inventoryLot(requireDataMap(body));
  });

  Future<Result<KitchenInventoryLot>> disposeInventoryLot({required String lotId, required String reason}) =>
      guardResult(() async {
        final body = await api.post(ApiEndpoints.nutritionInventoryDispose(lotId), body: {'reason': reason.trim()});
        return KitchenInventoryMapper.inventoryLot(requireDataMap(body));
      });
}
