import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../mappers/kitchen_daily_mapper.dart';
import 'kitchen_ops_base.dart';

/// Mixin triển khai API Bếp hôm nay, Đối soát suất ăn & Cảnh báo dị ứng lớp.
mixin KitchenDailyMenuOpsMixin on KitchenOpsBaseRepository {
  Future<Result<DailyServingPlan>> getDailyServingPlan({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.mealServingsDaily, query: {'date': dateKey}, cancellation: cancellation);
      return KitchenDailyMapper.dailyServingPlan(body);
    });
  }

  Future<Result<List<MealServingOperation>>> getServingOperations({
    required String dateKey,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await api.get(
        ApiEndpoints.mealServingsOperations,
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      return KitchenDailyMapper.servingOperations(body);
    });
  }

  Future<Result<KitchenReconciliationReport>> getReconciliation({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(
        ApiEndpoints.mealServingsReconciliation,
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      return KitchenDailyMapper.reconciliation(body);
    });
  }

  Future<Result<MealServingOperation>> recordCooked({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  }) {
    return guardResult(() async {
      final body = await api.put(
        ApiEndpoints.mealServingCooked(classroomId),
        body: {'date': dateKey, 'count': count, 'note': note.trim()},
      );
      return KitchenDailyMapper.servingOperation(requireDataMap(body));
    });
  }

  Future<Result<MealServingOperation>> recordDelivered({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  }) {
    return guardResult(() async {
      final body = await api.put(
        ApiEndpoints.mealServingDelivered(classroomId),
        body: {'date': dateKey, 'count': count, 'note': note.trim()},
      );
      return KitchenDailyMapper.servingOperation(requireDataMap(body));
    });
  }

  Future<Result<KitchenDayClosing>> closeReconciliation({
    required String dateKey,
    required int leftoverCookedCount,
    required int disposedCookedCount,
    String note = '',
  }) {
    return guardResult(() async {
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
  }

  Future<Result<List<KitchenClassroomSummary>>> getKitchenClassrooms({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.nutritionClassrooms, cancellation: cancellation);
      return KitchenDailyMapper.classrooms(body);
    });
  }

  Future<Result<ClassroomAllergySummary>> getClassroomDietaryAlerts({
    required String classroomId,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.dietaryAlerts(classroomId), cancellation: cancellation);
      return KitchenDailyMapper.dietaryAlerts(classroomId, body);
    });
  }
}
