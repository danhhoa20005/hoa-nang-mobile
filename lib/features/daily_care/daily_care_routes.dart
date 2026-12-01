import 'package:go_router/go_router.dart';

import 'presentation/pages/teacher_care_history_page.dart';

/// Đường dẫn toàn màn hình của feature sổ chăm sóc (dùng cho `context.push`).
abstract final class DailyCarePaths {
  static const teacherHistory = '/teacher/care/history';
}

/// Route toàn màn hình của feature `daily_care` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> dailyCareRoutes() => [
  GoRoute(path: DailyCarePaths.teacherHistory, builder: (_, _) => const TeacherCareHistoryPage()),
];
