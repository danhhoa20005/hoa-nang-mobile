import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/nutrition_entities.dart';

/// Hợp đồng đọc thực đơn tuần và cảnh báo dị ứng theo lớp.
abstract interface class NutritionRepository {
  Future<Result<List<WeeklyMenu>>> getMenus({Cancellation? cancellation});

  Future<Result<ClassroomDietaryAlerts>> getClassroomDietaryAlerts(String classroomId, {Cancellation? cancellation});
}
