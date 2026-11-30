import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/notifications_page.dart';

export '../../app/router/app_paths.dart' show NotificationsPaths;

/// Route toàn màn hình của feature `notifications` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> notificationsRoutes() => [
  GoRoute(path: NotificationsPaths.parent, builder: (_, _) => const NotificationsPage()),
  GoRoute(path: NotificationsPaths.teacher, builder: (_, _) => const NotificationsPage()),
];
