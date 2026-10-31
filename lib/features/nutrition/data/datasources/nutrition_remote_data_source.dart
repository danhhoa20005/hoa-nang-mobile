import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/classroom_dietary_alert_model.dart';
import '../models/weekly_menu_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Thực đơn & Dinh dưỡng (`nutrition`).
abstract interface class NutritionRemoteDataSource {
  Future<List<WeeklyMenuModel>> getWeeklyMenus({
    String? classroomId,
    int? weekNumber,
    String? schoolYear,
  });

  Future<WeeklyMenuModel> getMenuById(String menuId);

  Future<ClassroomDietaryAlertModel> getClassroomDietaryAlerts(
    String classroomId,
  );
}

/// Triển khai [NutritionRemoteDataSource] gọi [ApiClient].
class NutritionRemoteDataSourceImpl implements NutritionRemoteDataSource {
  const NutritionRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<WeeklyMenuModel>> getWeeklyMenus({
    String? classroomId,
    int? weekNumber,
    String? schoolYear,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.nutritionMenus,
      queryParameters: {
        if (classroomId != null && classroomId.isNotEmpty)
          'classroomId': classroomId,
        'weekNumber': ?weekNumber,
        if (schoolYear != null && schoolYear.isNotEmpty)
          'schoolYear': schoolYear,
      },
    );
    final raw = response is Map<String, dynamic> ? response['data'] : response;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WeeklyMenuModel.fromJson)
        .toList();
  }

  @override
  Future<WeeklyMenuModel> getMenuById(String menuId) async {
    final response = await _apiClient.get(
      ApiEndpoints.nutritionMenuById(menuId),
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Không thể đọc chi tiết thực đơn từ máy chủ.',
      );
    }
    return WeeklyMenuModel.fromJson(data);
  }

  @override
  Future<ClassroomDietaryAlertModel> getClassroomDietaryAlerts(
    String classroomId,
  ) async {
    final response = await _apiClient.get(
      ApiEndpoints.classroomDietaryAlerts(classroomId),
    );
    final data =
        response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : (response is Map<String, dynamic>
              ? response
              : const <String, dynamic>{});
    return ClassroomDietaryAlertModel.fromJson(
      data,
      fallbackClassroomId: classroomId,
    );
  }
}
