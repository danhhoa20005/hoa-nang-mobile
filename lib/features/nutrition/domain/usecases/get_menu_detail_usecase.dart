import '../entities/weekly_menu.dart';
import '../repositories/nutrition_repository.dart';

/// UseCase tải chi tiết một thực đơn tuần theo định danh (`GET /api/nutrition/menus/:id`).
class GetMenuDetailUseCase {
  const GetMenuDetailUseCase(this._repository);

  final NutritionRepository _repository;

  Future<WeeklyMenu> call(String menuId) {
    return _repository.getMenuById(menuId);
  }
}
