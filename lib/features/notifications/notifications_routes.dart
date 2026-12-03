import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/notifications_page.dart';

export '../../app/router/app_paths.dart' show NotificationsPaths;

/// Route toàn màn hình của feature `notifications` cho tất cả 7 vai trò được hỗ trợ.
List<RouteBase> notificationsRoutes() => [
  for (final role in AppPaths.supportedRoles)
    GoRoute(path: NotificationsPaths.forRole(role), builder: (_, _) => const NotificationsPage()),
];
