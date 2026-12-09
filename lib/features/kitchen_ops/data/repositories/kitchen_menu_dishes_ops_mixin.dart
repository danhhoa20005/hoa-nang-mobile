import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../mappers/kitchen_menu_mapper.dart';
import 'kitchen_ops_base.dart';

/// Mixin triển khai API Thực đơn tuần và Danh mục món ăn của `KitchenOpsRepository`.
mixin KitchenMenuDishesOpsMixin on KitchenOpsBaseRepository {
  Future<Result<List<KitchenWeeklyMenu>>> getMenus({String? classroomId, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.menus, query: {'classroomId': classroomId}, cancellation: cancellation);
      return KitchenMenuMapper.menus(body);
    });
  }

  Future<Result<KitchenWeeklyMenu>> createMenu({
    required String classroomId,
    required String startDateKey,
    required List<KitchenMenuDay> days,
    String dietaryType = 'standard',
    String medicalNotes = '',
    List<String> allergensExcluded = const [],
  }) {
    return guardResult(() async {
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
  }

  Future<Result<KitchenWeeklyMenu>> updateMenu({
    required String menuId,
    required List<KitchenMenuDay> days,
    String? dietaryType,
    String? medicalNotes,
    List<String>? allergensExcluded,
  }) {
    return guardResult(() async {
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
  }

  Future<Result<List<KitchenMenuAllergyWarning>>> checkMenuAllergies({
    required String classroomId,
    required List<KitchenMenuDay> days,
  }) {
    return guardResult(() async {
      final body = await api.post(
        ApiEndpoints.menusCheckAllergies,
        body: {'classroomId': classroomId, 'days': KitchenMenuMapper.serializeDays(days)},
      );
      return KitchenMenuMapper.checkAllergiesResponse(body);
    });
  }

  Future<Result<KitchenWeeklyMenu>> cloneMenu({
    required String sourceMenuId,
    required String targetClassroomId,
    required int targetWeekNumber,
    required String targetSchoolYear,
    required String targetStartDateKey,
    required String targetEndDateKey,
  }) {
    return guardResult(() async {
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
  }

  Future<Result<KitchenWeeklyMenu>> submitMenu({required String menuId, String note = ''}) {
    return guardResult(() async {
      final body = await api.post(ApiEndpoints.menuSubmit(menuId), body: {'note': note.trim()});
      return KitchenMenuMapper.menu(requireDataMap(body));
    });
  }

  Future<Result<List<KitchenDish>>> getDishes({String? search, String? category, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(
        ApiEndpoints.nutritionDishes,
        query: {'search': search, 'category': category},
        cancellation: cancellation,
      );
      return KitchenMenuMapper.dishes(body);
    });
  }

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
  }) {
    return guardResult(() async {
      final body = await api.post(
        ApiEndpoints.nutritionDishes,
        body: _dishBody(
          name: name,
          category: category,
          calories: calories,
          servingSizeGram: servingSizeGram,
          protein: protein,
          fat: fat,
          carbs: carbs,
          allergens: allergens,
          recipe: recipe,
        ),
      );
      return KitchenMenuMapper.dish(requireDataMap(body));
    });
  }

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
  }) {
    return guardResult(() async {
      final body = await api.put(
        ApiEndpoints.nutritionDish(dishId),
        body: _dishBody(
          name: name,
          category: category,
          calories: calories,
          servingSizeGram: servingSizeGram,
          protein: protein,
          fat: fat,
          carbs: carbs,
          allergens: allergens,
          recipe: recipe,
        ),
      );
      return KitchenMenuMapper.dish(requireDataMap(body));
    });
  }

  Future<Result<String>> deleteDish({required String dishId}) {
    return guardResult(() async {
      final body = await api.delete(ApiEndpoints.nutritionDish(dishId));
      return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pKitchMsgDishDeleted());
    });
  }

  static JsonMap _dishBody({
    required String name,
    required String category,
    required double calories,
    required double servingSizeGram,
    required double protein,
    required double fat,
    required double carbs,
    required List<String> allergens,
    required String recipe,
  }) => {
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
