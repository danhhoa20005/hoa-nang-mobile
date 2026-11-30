import 'package:go_router/go_router.dart';

import 'presentation/pages/parent_attendance_page.dart';
import 'presentation/pages/teacher_attendance_page.dart';

/// Đường dẫn toàn màn hình của feature `attendance`.
abstract final class AttendancePaths {
  static const parent = '/parent/attendance';
  static const teacher = '/teacher/attendance';
  static const parentLeaveRequestNew = '/parent/leave-requests/new';
}

/// Route toàn màn hình của feature `attendance` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> attendanceRoutes() => [
  GoRoute(path: AttendancePaths.parent, builder: (_, _) => const ParentAttendancePage()),
  GoRoute(path: AttendancePaths.teacher, builder: (_, _) => const TeacherAttendancePage()),
];
