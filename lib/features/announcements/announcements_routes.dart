import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/announcement_form_page.dart';
import 'presentation/pages/announcements_page.dart';

export '../../app/router/app_paths.dart' show AnnouncementsPaths;

/// Route toàn màn hình của feature `announcements` (`/parent`, `/teacher`, `/principal`).
List<RouteBase> announcementsRoutes() => [
  GoRoute(path: AnnouncementsPaths.parentList, builder: (_, _) => const AnnouncementsPage()),
  GoRoute(path: AnnouncementsPaths.teacherList, builder: (_, _) => const AnnouncementsPage()),
  GoRoute(path: AnnouncementsPaths.teacherNew, builder: (_, _) => const AnnouncementFormPage()),
  GoRoute(path: AnnouncementsPaths.principalList, builder: (_, _) => const AnnouncementsPage()),
  GoRoute(path: AnnouncementsPaths.principalNew, builder: (_, _) => const AnnouncementFormPage()),
];
