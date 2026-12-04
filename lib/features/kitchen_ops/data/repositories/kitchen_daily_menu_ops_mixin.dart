import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../mappers/kitchen_daily_mapper.dart';
import '../mappers/kitchen_menu_mapper.dart';
import 'kitchen_ops_base.dart';

/// Mixin triển khai API Bếp hôm nay, Thực đơn tuần và Danh mục món ăn.
mixin KitchenDailyMenuOpsMixin on KitchenOpsBaseRepository {
  Future<Result<DailyServingPlan>> getDailyServingPlan({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(
          ApiEndpoints.mealServingsDaily,
          query: {'date': dateKey},
          cancellation: cancellation,
        );
        return KitchenDailyMapper.dailyServingPlan(body);
      });

  Future<Result<List<MealServingOperation>>> getServingOperations({
    required String dateKey,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await api.get(
      ApiEndpoints.mealServingsOperations,
      query: {'date': dateKey},
      cancellation: cancellation,
    );
    return KitchenDailyMapper.servingOperations(body);
  });

  Future<Result<KitchenReconciliationReport>> getReconciliation({
    required String dateKey,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await api.get(
      ApiEndpoints.mealServingsReconciliation,
      query: {'date': dateKey},
      cancellation: cancellation,
    );
    return KitchenDailyMapper.reconciliation(body);
  });

  Future<Result<MealServingOperation>> recordCooked({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  }) => guardResult(() async {
    final body = await api.put(
      ApiEndpoints.mealServingCooked(classroomId),
      body: {'date': dateKey, 'count': count, 'note': note.trim()},
    );
    return KitchenDailyMapper.servingOperation(requireDataMap(body));
  });

  Future<Result<MealServingOperation>> recordDelivered({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  }) => guardResult(() async {
    final body = await api.put(
      ApiEndpoints.mealServingDelivered(classroomId),
      body: {'date': dateKey, 'count': count, 'note': note.trim()},
    );
    return KitchenDailyMapper.servingOperation(requireDataMap(body));
  });

  Future<Result<KitchenDayClosing>> closeReconciliation({
    required String dateKey,
    required int leftoverCookedCount,
    required int disposedCookedCount,
    String note = '',
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.mealServingsReconciliationClose,
      body: {
        'date': dateKey,
        'leftoverCookedCount': leftoverCookedCount,
        'disposedCookedCount': disposedCookedCount,
        'note': note.trim(),
      },
    );
    return KitchenDailyMapper.dayClosing(requireDataMap(body));
  });

  Future<Result<List<KitchenClassroomSummary>>> getKitchenClassrooms({Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.nutritionClassrooms, cancellation: cancellation);
        return KitchenDailyMapper.classrooms(body);
      });

  Future<Result<ClassroomAllergySummary>> getClassroomDietaryAlerts({
    required String classroomId,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await api.get(ApiEndpoints.dietaryAlerts(classroomId), cancellation: cancellation);
    return KitchenDailyMapper.dietaryAlerts(classroomId, body);
  });

  Future<Result<List<KitchenWeeklyMenu>>> getMenus({String? classroomId, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.menus, query: {'classroomId': classroomId}, cancellation: cancellation);
        return KitchenMenuMapper.menus(body);
      });

  Future<Result<KitchenWeeklyMenu>> createMenu({
    required String classroomId,
    required String startDateKey,
    required List<KitchenMenuDay> days,
    String dietaryType = 'standard',
    String medicalNotes = '',
    List<String> allergensExcluded = const [],
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.menus,
      body: {
        'classroomId': classroomId,
        'startDate': startDateKey,
        'dietaryType': dietaryType,
        'medicalNotes': medicalNotes.trim(),
        'allergensExcluded': allergensExcluded,
        'days': KitchenMenuMapper.serializeDays(days),
      },
    );
    return KitchenMenuMapper.menu(requireDataMap(body));
  });

  Future<Result<KitchenWeeklyMenu>> updateMenu({
    required String menuId,
    required List<KitchenMenuDay> days,
    String? dietaryType,
    String? medicalNotes,
    List<String>? allergensExcluded,
  }) => guardResult(() async {
    final body = await api.put(
      ApiEndpoints.menu(menuId),
      body: {
        'days': KitchenMenuMapper.serializeDays(days),
        'dietaryType': ?dietaryType,
        if (medicalNotes != null) 'medicalNotes': medicalNotes.trim(),
        'allergensExcluded': ?allergensExcluded,
      },
    );
    return KitchenMenuMapper.menu(requireDataMap(body));
  });

  Future<Result<List<KitchenMenuAllergyWarning>>> checkMenuAllergies({
    required String classroomId,
    required List<KitchenMenuDay> days,
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.menusCheckAllergies,
      body: {'classroomId': classroomId, 'days': KitchenMenuMapper.serializeDays(days)},
    );
    return KitchenMenuMapper.checkAllergiesResponse(body);
  });

  Future<Result<KitchenWeeklyMenu>> cloneMenu({
    required String sourceMenuId,
    required String targetClassroomId,
    required int targetWeekNumber,
    required String targetSchoolYear,
    required String targetStartDateKey,
    required String targetEndDateKey,
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.menusClone,
      body: {
        'sourceMenuId': sourceMenuId,
        'targetClassroomId': targetClassroomId,
        'targetWeekNumber': targetWeekNumber,
        'targetSchoolYear': targetSchoolYear,
        'targetStartDate': targetStartDateKey,
        'targetEndDate': targetEndDateKey,
      },
    );
    return KitchenMenuMapper.menu(requireDataMap(body));
  });

  Future<Result<KitchenWeeklyMenu>> submitMenu({required String menuId, String note = ''}) => guardResult(() async {
    final body = await api.post(ApiEndpoints.menuSubmit(menuId), body: {'note': note.trim()});
    return KitchenMenuMapper.menu(requireDataMap(body));
  });

  Future<Result<List<KitchenDish>>> getDishes({String? search, String? category, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(
          ApiEndpoints.nutritionDishes,
          query: {'search': search, 'category': category},
          cancellation: cancellation,
        );
        return KitchenMenuMapper.dishes(body);
      });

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
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.nutritionDishes,
      body: _dishBody(name, category, calories, servingSizeGram, protein, fat, carbs, allergens, recipe),
    );
    return KitchenMenuMapper.dish(requireDataMap(body));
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
  }) => guardResult(() async {
    final body = await api.put(
      ApiEndpoints.nutritionDish(dishId),
      body: _dishBody(name, category, calories, servingSizeGram, protein, fat, carbs, allergens, recipe),
    );
    return KitchenMenuMapper.dish(requireDataMap(body));
  });

  Future<Result<String>> deleteDish({required String dishId}) => guardResult(() async {
    final body = await api.delete(ApiEndpoints.nutritionDish(dishId));
    return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pKitchMsgDishDeleted());
  });

  static JsonMap _dishBody(
    String name,
    String category,
    double calories,
    double servingSizeGram,
    double protein,
    double fat,
    double carbs,
    List<String> allergens,
    String recipe,
  ) => {
    'name': name.trim(),
    'category': category,
    'calories': calories,
    'servingSizeGram': servingSizeGram,
    'protein': protein,
    'fat': fat,
    'carbs': carbs,
    'allergens': allergens,
    'recipe': recipe.trim(),
  };
}
