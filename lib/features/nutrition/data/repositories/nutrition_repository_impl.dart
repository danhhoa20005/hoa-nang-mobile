import '../../domain/entities/classroom_dietary_alert.dart';
import '../../domain/entities/weekly_menu.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../datasources/nutrition_remote_data_source.dart';

/// Triển khai kho dữ liệu Thực đơn & Dinh dưỡng (`NutritionRepositoryImpl`).
class NutritionRepositoryImpl implements NutritionRepository {
  const NutritionRepositoryImpl({required this.remoteDataSource});

  final NutritionRemoteDataSource remoteDataSource;

  @override
  Future<List<WeeklyMenu>> getWeeklyMenus({
    String? classroomId,
    int? weekNumber,
    String? schoolYear,
  }) async {
    final models = await remoteDataSource.getWeeklyMenus(
      classroomId: classroomId,
      weekNumber: weekNumber,
      schoolYear: schoolYear,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<WeeklyMenu> getMenuById(String menuId) async {
    final model = await remoteDataSource.getMenuById(menuId);
    return model.toEntity();
  }

  @override
  Future<ClassroomDietaryAlert> getClassroomDietaryAlerts(
    String classroomId,
  ) async {
    final model = await remoteDataSource.getClassroomDietaryAlerts(classroomId);
    return model.toEntity();
  }
}
