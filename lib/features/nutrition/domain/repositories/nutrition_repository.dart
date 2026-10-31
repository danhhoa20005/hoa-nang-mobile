import '../entities/classroom_dietary_alert.dart';
import '../entities/weekly_menu.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Thực đơn & Dinh dưỡng (`nutrition` — `P3-01`).
abstract interface class NutritionRepository {
  /// Tải danh sách thực đơn tuần (`GET /api/nutrition/menus`).
  Future<List<WeeklyMenu>> getWeeklyMenus({
    String? classroomId,
    int? weekNumber,
    String? schoolYear,
  });

  /// Tải chi tiết một thực đơn tuần theo ID (`GET /api/nutrition/menus/:id`).
  Future<WeeklyMenu> getMenuById(String menuId);

  /// Tải cảnh báo dị ứng dinh dưỡng của lớp (`GET /api/nutrition/classrooms/:id/dietary-alerts`).
  Future<ClassroomDietaryAlert> getClassroomDietaryAlerts(String classroomId);
}
