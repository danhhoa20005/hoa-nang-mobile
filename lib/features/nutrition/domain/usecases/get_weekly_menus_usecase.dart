import '../entities/weekly_menu.dart';
import '../repositories/nutrition_repository.dart';

/// Tham số truy vấn danh sách thực đơn tuần.
class GetWeeklyMenusParams {
  const GetWeeklyMenusParams({
    this.classroomId,
    this.weekNumber,
    this.schoolYear,
  });

  final String? classroomId;
  final int? weekNumber;
  final String? schoolYear;
}

/// UseCase tải danh sách thực đơn tuần (`GET /api/nutrition/menus`).
class GetWeeklyMenusUseCase {
  const GetWeeklyMenusUseCase(this._repository);

  final NutritionRepository _repository;

  Future<List<WeeklyMenu>> call([
    GetWeeklyMenusParams params = const GetWeeklyMenusParams(),
  ]) {
    return _repository.getWeeklyMenus(
      classroomId: params.classroomId,
      weekNumber: params.weekNumber,
      schoolYear: params.schoolYear,
    );
  }
}
