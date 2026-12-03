import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/kitchen_daily_entities.dart';
import '../entities/kitchen_inventory_entities.dart';
import '../entities/kitchen_menu_entities.dart';
import '../entities/kitchen_ops_resource_entities.dart';
import '../entities/kitchen_safety_entities.dart';

/// Hợp đồng truy cập dữ liệu cho phân hệ Bếp & Dinh dưỡng (`kitchen_ops`).
///
/// SECURITY: Không bao giờ gọi `GET /classrooms`, `GET /students` hay
/// `POST /nutrition/food-inspections` (403/410 với vai trò chef).
abstract interface class KitchenOpsRepository {
  // ── Bếp hôm nay: suất ăn & đối soát ────────────────────────────────────────
  Future<Result<DailyServingPlan>> getDailyServingPlan({required String dateKey, Cancellation? cancellation});
  Future<Result<List<MealServingOperation>>> getServingOperations({
    required String dateKey,
    Cancellation? cancellation,
  });
  Future<Result<KitchenReconciliationReport>> getReconciliation({required String dateKey, Cancellation? cancellation});
  Future<Result<MealServingOperation>> recordCooked({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  });
  Future<Result<MealServingOperation>> recordDelivered({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  });
  Future<Result<KitchenDayClosing>> closeReconciliation({
    required String dateKey,
    required int leftoverCookedCount,
    required int disposedCookedCount,
    String note = '',
  });

  // ── Lớp học, cảnh báo dị ứng, thực đơn & món ăn ────────────────────────────
  Future<Result<List<KitchenClassroomSummary>>> getKitchenClassrooms({Cancellation? cancellation});
  Future<Result<ClassroomAllergySummary>> getClassroomDietaryAlerts({
    required String classroomId,
    Cancellation? cancellation,
  });
  Future<Result<List<KitchenWeeklyMenu>>> getMenus({String? classroomId, Cancellation? cancellation});
  Future<Result<KitchenWeeklyMenu>> createMenu({
    required String classroomId,
    required String startDateKey,
    required List<KitchenMenuDay> days,
    String dietaryType = 'standard',
    String medicalNotes = '',
    List<String> allergensExcluded = const [],
  });
  Future<Result<KitchenWeeklyMenu>> updateMenu({
    required String menuId,
    required List<KitchenMenuDay> days,
    String? dietaryType,
    String? medicalNotes,
    List<String>? allergensExcluded,
  });
  Future<Result<List<KitchenMenuAllergyWarning>>> checkMenuAllergies({
    required String classroomId,
    required List<KitchenMenuDay> days,
  });
  Future<Result<KitchenWeeklyMenu>> cloneMenu({
    required String sourceMenuId,
    required String targetClassroomId,
    required int targetWeekNumber,
    required String targetSchoolYear,
    required String targetStartDateKey,
    required String targetEndDateKey,
  });
  Future<Result<KitchenWeeklyMenu>> submitMenu({required String menuId, String note = ''});

  Future<Result<List<KitchenDish>>> getDishes({String? search, String? category, Cancellation? cancellation});
  Future<Result<KitchenDish>> createDish({
    required String name,
    required String category,
    double calories = 0,
    double servingSizeGram = 100,
    double protein = 0,
    double fat = 0,
    double carbs = 0,
    List<String> allergens = const [],
    String recipe = '',
  });
  Future<Result<KitchenDish>> updateDish({
    required String dishId,
    required String name,
    required String category,
    double calories = 0,
    double servingSizeGram = 100,
    double protein = 0,
    double fat = 0,
    double carbs = 0,
    List<String> allergens = const [],
    String recipe = '',
  });
  Future<Result<String>> deleteDish({required String dishId});

  // ── ATTP 3 bước & Lưu mẫu 24h ──────────────────────────────────────────────
  Future<Result<KitchenSafetyDayReport>> getSafetyDay({required String dateKey, Cancellation? cancellation});
  Future<Result<List<KitchenFoodInspection>>> getFoodInspections({Cancellation? cancellation});
  Future<Result<KitchenFoodInspection>> recordSafetyStep({
    required String dateKey,
    required KitchenMealSlot mealType,
    required int step,
    required Map<String, Object?> checks,
    String note = '',
  });
  Future<Result<List<KitchenFoodSample>>> getFoodSamples({Cancellation? cancellation});
  Future<Result<KitchenFoodSample>> createFoodSample({
    required String sampleCode,
    required String mealDateKey,
    required KitchenMealSlot mealType,
    required String dishName,
    String dishCategory = 'Món chính',
    required double sampleWeightGram,
    String sampleUnit = 'g',
    required double storageTemperature,
    required String storageFridge,
    String notes = '',
  });
  Future<Result<KitchenFoodSample>> disposeFoodSample({
    required String sampleId,
    required String status,
    String notes = '',
  });

  // ── Kho FEFO & Nguyên liệu ─────────────────────────────────────────────────
  Future<Result<List<KitchenIngredient>>> getIngredients({Cancellation? cancellation});
  Future<Result<KitchenIngredient>> createIngredient({
    required String name,
    required String category,
    required String unit,
    double minStockAlert = 5,
    String description = '',
  });
  Future<Result<List<KitchenInventoryLot>>> getInventory({Cancellation? cancellation});
  Future<Result<KitchenInventoryAlerts>> getInventoryAlerts({Cancellation? cancellation});
  Future<Result<List<KitchenInventoryTransaction>>> getInventoryTransactions({
    String? type,
    String? startDate,
    String? endDate,
    Cancellation? cancellation,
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
  });
  Future<Result<KitchenInventoryTransaction>> exportInventoryFefo({
    required String ingredientId,
    required double quantity,
    required String mealDateKey,
    String mealType = 'lunch',
    String reason = '',
  });
  Future<Result<KitchenInventoryLot>> returnInventoryLot({
    required String lotId,
    required double quantity,
    required String sourceExportTransactionId,
    String reason = '',
  });
  Future<Result<KitchenInventoryLot>> disposeInventoryLot({required String lotId, required String reason});

  // ── Đề xuất, Mua sắm, Nhà cung cấp & Thiết bị ──────────────────────────────
  Future<Result<List<KitchenRequest>>> getKitchenRequests({Cancellation? cancellation});
  Future<Result<KitchenRequest>> createKitchenRequest({
    required String requestCode,
    required String requestType,
    required String title,
    required List<KitchenRequestItem> items,
    String priority = 'medium',
    String? neededByDateKey,
  });
  Future<Result<List<ProcurementCatalogItem>>> getProcurementItems({Cancellation? cancellation});
  Future<Result<List<KitchenProcurementRequest>>> getProcurementRequests({Cancellation? cancellation});
  Future<Result<KitchenProcurementRequest>> createProcurementRequest({
    required String category,
    required String reason,
    required List<ProcurementRequestItem> items,
    String urgency = 'normal',
    String requesterDepartment = 'Bếp ăn',
  });
  Future<Result<List<KitchenSupplier>>> getSuppliers({Cancellation? cancellation});
  Future<Result<KitchenSupplier>> createSupplier({
    required String name,
    required String code,
    required String phone,
    String contactPerson = '',
    String email = '',
    String address = '',
    List<String> categories = const [],
    String note = '',
  });
  Future<Result<List<KitchenEquipment>>> getEquipments({Cancellation? cancellation});
  Future<Result<KitchenEquipment>> createEquipment({
    required String name,
    required String code,
    required String category,
    String condition = 'good',
    String location = 'Bếp ăn chính',
    String notes = '',
  });
  Future<Result<KitchenEquipment>> logEquipmentMaintenance({
    required String equipmentId,
    required String description,
    int cost = 0,
    String technician = '',
    String notes = '',
    String? newCondition,
  });
}
