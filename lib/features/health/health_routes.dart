import 'package:go_router/go_router.dart';

import 'presentation/pages/student_health_page.dart';
import 'presentation/pages/student_profile_page.dart';

/// Đường dẫn tuyệt đối của feature `health` cho điều hướng chéo.
abstract final class HealthPaths {
  static const health = '/parent/health';
  static const profile = '/parent/profile';
}

/// Route toàn màn hình của feature `health` (`/parent/health`, `/parent/profile`).
List<RouteBase> healthRoutes() => [
  GoRoute(path: HealthPaths.health, builder: (_, _) => const StudentHealthPage()),
  GoRoute(path: HealthPaths.profile, builder: (_, _) => const StudentProfilePage()),
];
