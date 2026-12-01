import 'package:go_router/go_router.dart';

import 'presentation/pages/create_pickup_page.dart';
import 'presentation/pages/teacher_pickup_page.dart';

/// Đường dẫn toàn màn hình của feature đón trả trẻ (dùng cho `context.push`).
abstract final class PickupsPaths {
  static const parentNew = '/parent/pickups/new';
  static const teacherRoster = '/teacher/pickups';
}

/// Route toàn màn hình của feature `pickups` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> pickupsRoutes() => [
  GoRoute(path: PickupsPaths.parentNew, builder: (_, _) => const CreatePickupPage()),
  GoRoute(path: PickupsPaths.teacherRoster, builder: (_, _) => const TeacherPickupPage()),
];
