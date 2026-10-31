import '../entities/classroom_dietary_alert.dart';
import '../repositories/nutrition_repository.dart';

/// UseCase tải cảnh báo dị ứng dinh dưỡng của lớp học (`GET /api/nutrition/classrooms/:id/dietary-alerts`).
class GetClassroomDietaryAlertsUseCase {
  const GetClassroomDietaryAlertsUseCase(this._repository);

  final NutritionRepository _repository;

  Future<ClassroomDietaryAlert> call(String classroomId) {
    return _repository.getClassroomDietaryAlerts(classroomId);
  }
}
