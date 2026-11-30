import 'package:go_router/go_router.dart';

import '../auth/domain/entities/auth_entities.dart';
import 'presentation/pages/notifications_page.dart';

/// Đường dẫn của feature thông báo (dùng cho `context.push`).
abstract final class NotificationsPaths {
  static const parent = '/parent/notifications';
  static const teacher = '/teacher/notifications';

  static String forRole(UserRole role) => role == UserRole.teacher ? teacher : parent;
}

/// Route toàn màn hình của feature `notifications` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> notificationsRoutes() => [
  GoRoute(path: NotificationsPaths.parent, builder: (_, _) => const NotificationsPage()),
  GoRoute(path: NotificationsPaths.teacher, builder: (_, _) => const NotificationsPage()),
];
