import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/parent_attendance_page.dart';
import 'presentation/pages/teacher_attendance_page.dart';

export '../../app/router/app_paths.dart' show AttendancePaths;

/// Route toàn màn hình của feature `attendance` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> attendanceRoutes() => [
  GoRoute(path: AttendancePaths.parent, builder: (_, _) => const ParentAttendancePage()),
  GoRoute(path: AttendancePaths.teacher, builder: (_, _) => const TeacherAttendancePage()),
];
