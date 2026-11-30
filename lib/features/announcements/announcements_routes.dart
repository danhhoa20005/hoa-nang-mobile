import 'package:go_router/go_router.dart';

import '../auth/domain/entities/auth_entities.dart';
import 'presentation/pages/announcement_form_page.dart';
import 'presentation/pages/announcements_page.dart';

/// Đường dẫn của feature thông báo lớp (dùng cho `context.push`).
abstract final class AnnouncementsPaths {
  static const parentList = '/parent/announcements';
  static const teacherList = '/teacher/announcements';
  static const teacherNew = '/teacher/announcements/new';

  static String forRole(UserRole role) => role == UserRole.teacher ? teacherList : parentList;
}

/// Route toàn màn hình của feature `announcements` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> announcementsRoutes() => [
  GoRoute(path: AnnouncementsPaths.parentList, builder: (_, _) => const AnnouncementsPage()),
  GoRoute(path: AnnouncementsPaths.teacherList, builder: (_, _) => const AnnouncementsPage()),
  GoRoute(path: AnnouncementsPaths.teacherNew, builder: (_, _) => const AnnouncementFormPage()),
];
