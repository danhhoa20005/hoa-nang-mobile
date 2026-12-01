import 'package:go_router/go_router.dart';

import 'presentation/pages/nutrition_menu_page.dart';

/// Đường dẫn tuyệt đối của feature `nutrition`.
abstract final class NutritionPaths {
  static const parentMenu = '/parent/menu';
  static const teacherMenu = '/teacher/menu';
}

/// Route toàn màn hình của feature `nutrition` (`/parent/menu`, `/teacher/menu`).
List<RouteBase> nutritionRoutes() => [
  GoRoute(path: NutritionPaths.parentMenu, builder: (_, _) => const ParentMenuPage()),
  GoRoute(path: NutritionPaths.teacherMenu, builder: (_, _) => const TeacherMenuPage()),
];
