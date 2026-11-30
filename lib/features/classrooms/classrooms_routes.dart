import 'package:go_router/go_router.dart';

import 'presentation/pages/student_detail_page.dart';

/// Đường dẫn của feature `classrooms`.
abstract final class ClassroomsPaths {
  static const studentDetailPattern = '/teacher/students/:studentId';
  static String studentDetail(String studentId) => '/teacher/students/$studentId';
  static const teacherContacts = '/teacher/contacts';
  static const teacherAttendance = '/teacher/attendance';
}

/// Route toàn màn hình của feature `classrooms` (`/teacher/students/:studentId`).
List<RouteBase> classroomsRoutes() => [
  GoRoute(
    path: ClassroomsPaths.studentDetailPattern,
    builder: (_, state) => StudentDetailPage(studentId: state.pathParameters['studentId'] ?? ''),
  ),
];
