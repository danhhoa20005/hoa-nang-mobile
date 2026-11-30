import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/nutrition_entities.dart';
import '../repositories/nutrition_repository.dart';

class GetWeeklyMenus {
  const GetWeeklyMenus(this._repository);

  final NutritionRepository _repository;

  Future<Result<List<WeeklyMenu>>> call({Cancellation? cancellation}) =>
      _repository.getMenus(cancellation: cancellation);
}

class GetClassroomDietaryAlerts {
  const GetClassroomDietaryAlerts(this._repository);

  final NutritionRepository _repository;

  Future<Result<ClassroomDietaryAlerts>> call(String classroomId, {Cancellation? cancellation}) =>
      _repository.getClassroomDietaryAlerts(classroomId, cancellation: cancellation);
}
