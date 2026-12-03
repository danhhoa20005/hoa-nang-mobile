import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import '../auth/domain/entities/auth_entities.dart';
import 'presentation/pages/staff_tasks_page.dart';

export '../../app/router/app_paths.dart' show StaffTasksPaths;

/// Route toàn màn hình của feature `staff_tasks` cho các vai trò nhân sự.
///
/// NOTE: Với `chef`, `/chef/tasks` đã là tab chính thứ 4 trong `chefShellRoute()`,
/// nên không đăng ký trùng ở root navigator.
List<RouteBase> staffTasksRoutes() => [
  for (final role in AppPaths.staffRoles)
    if (role != UserRole.chef) GoRoute(path: StaffTasksPaths.forRole(role), builder: (_, _) => const StaffTasksPage()),
];
