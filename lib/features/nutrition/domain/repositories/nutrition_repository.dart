import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/nutrition_entities.dart';

/// Hợp đồng đọc thực đơn tuần, cảnh báo dị ứng và xác nhận nhận suất ăn theo lớp.
abstract interface class NutritionRepository {
  Future<Result<List<WeeklyMenu>>> getMenus({String? classroomId, Cancellation? cancellation});

  Future<Result<ClassroomDietaryAlerts>> getClassroomDietaryAlerts(String classroomId, {Cancellation? cancellation});

  Future<Result<List<MealServingRecord>>> getMealServings({required String dateKey, Cancellation? cancellation});

  Future<Result<int?>> getPlannedClassServings({
    required String classroomId,
    required String dateKey,
    Cancellation? cancellation,
  });

  Future<Result<MealServingRecord>> confirmMealReceived({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  });
}
