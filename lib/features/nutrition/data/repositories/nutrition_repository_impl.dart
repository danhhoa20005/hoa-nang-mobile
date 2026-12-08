import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../mappers/nutrition_mapper.dart';

/// Triển khai [NutritionRepository] gọi `/nutrition/menus`, `/nutrition/classrooms/:id/dietary-alerts`,
/// `/nutrition/servings/operations` và `/nutrition/servings/daily`.
class NutritionRepositoryImpl implements NutritionRepository {
  const NutritionRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<WeeklyMenu>>> getMenus({String? classroomId, Cancellation? cancellation}) {
    if (classroomId != null && classroomId.trim().isEmpty) {
      return Future.value(const Result.success(<WeeklyMenu>[]));
    }
    return guardResult(() async {
      final trimmedClassId = classroomId?.trim();
      final body = await _client.get(
        ApiEndpoints.menus,
        query: (trimmedClassId != null && trimmedClassId.isNotEmpty) ? {'classroomId': trimmedClassId} : null,
        cancellation: cancellation,
      );
      return requireDataList(body).map(NutritionMapper.weeklyMenu).toList(growable: false);
    });
  }

  @override
  Future<Result<ClassroomDietaryAlerts>> getClassroomDietaryAlerts(String classroomId, {Cancellation? cancellation}) {
    final targetClassId = classroomId.trim();
    if (targetClassId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'CLASSROOM_REQUIRED')));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.dietaryAlerts(targetClassId), cancellation: cancellation);
      return NutritionMapper.dietaryAlerts(requireMap(body));
    });
  }

  @override
  Future<Result<List<MealServingRecord>>> getMealServings({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.mealServingsOperations,
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      return NutritionMapper.mealServings(body);
    });
  }

  @override
  Future<Result<int?>> getPlannedClassServings({
    required String classroomId,
    required String dateKey,
    Cancellation? cancellation,
  }) {
    final targetClassId = classroomId.trim();
    if (targetClassId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'CLASSROOM_REQUIRED')));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.mealServingsDaily,
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      return NutritionMapper.plannedClassServings(body, classroomId: targetClassId);
    });
  }

  @override
  Future<Result<MealServingRecord>> confirmMealReceived({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  }) {
    final targetClassId = classroomId.trim();
    if (targetClassId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'CLASSROOM_REQUIRED')));
    }
    return guardResult(() async {
      final body = await _client.put(
        ApiEndpoints.mealServingReceived(targetClassId),
        body: {'date': dateKey, 'count': count, 'note': note.trim()},
      );
      return NutritionMapper.mealServing(requireDataMap(body));
    });
  }
}
