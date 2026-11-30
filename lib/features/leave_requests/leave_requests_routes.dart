import 'package:go_router/go_router.dart';

import 'presentation/pages/leave_request_form_page.dart';
import 'presentation/pages/parent_leave_requests_page.dart';
import 'presentation/pages/teacher_leave_requests_page.dart';

/// Đường dẫn của feature đơn xin nghỉ (dùng cho `context.push`).
abstract final class LeaveRequestsPaths {
  static const parentList = '/parent/leave-requests';
  static const parentNew = '/parent/leave-requests/new';
  static const teacherList = '/teacher/leave-requests';
}

/// Route toàn màn hình của feature `leave_requests`.
List<RouteBase> leaveRequestsRoutes() => [
  GoRoute(path: LeaveRequestsPaths.parentList, builder: (_, _) => const ParentLeaveRequestsPage()),
  GoRoute(path: LeaveRequestsPaths.parentNew, builder: (_, _) => const LeaveRequestFormPage()),
  GoRoute(path: LeaveRequestsPaths.teacherList, builder: (_, _) => const TeacherLeaveRequestsPage()),
];
