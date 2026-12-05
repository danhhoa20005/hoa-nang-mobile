import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/nutrition_entities.dart';
import '../repositories/nutrition_repository.dart';

class GetWeeklyMenus {
  const GetWeeklyMenus(this._repository);

  final NutritionRepository _repository;

  Future<Result<List<WeeklyMenu>>> call({String? classroomId, Cancellation? cancellation}) =>
      _repository.getMenus(classroomId: classroomId, cancellation: cancellation);
}

class GetClassroomDietaryAlerts {
  const GetClassroomDietaryAlerts(this._repository);

  final NutritionRepository _repository;

  Future<Result<ClassroomDietaryAlerts>> call(String classroomId, {Cancellation? cancellation}) =>
      _repository.getClassroomDietaryAlerts(classroomId, cancellation: cancellation);
}

class GetMealServings {
  const GetMealServings(this._repository);

  final NutritionRepository _repository;

  Future<Result<List<MealServingRecord>>> call({required String dateKey, Cancellation? cancellation}) =>
      _repository.getMealServings(dateKey: dateKey, cancellation: cancellation);
}

class GetPlannedClassServings {
  const GetPlannedClassServings(this._repository);

  final NutritionRepository _repository;

  Future<Result<int?>> call({required String classroomId, required String dateKey, Cancellation? cancellation}) =>
      _repository.getPlannedClassServings(classroomId: classroomId, dateKey: dateKey, cancellation: cancellation);
}

class ConfirmMealReceived {
  const ConfirmMealReceived(this._repository);

  final NutritionRepository _repository;

  Future<Result<MealServingRecord>> call({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  }) => _repository.confirmMealReceived(classroomId: classroomId, dateKey: dateKey, count: count, note: note);
}
