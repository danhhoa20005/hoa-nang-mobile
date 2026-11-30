import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/student_detail_page.dart';

export '../../app/router/app_paths.dart' show ClassroomsPaths;

/// Route toàn màn hình của feature `classrooms` (`/teacher/students/:studentId`).
List<RouteBase> classroomsRoutes() => [
  GoRoute(
    path: ClassroomsPaths.studentDetailPattern,
    builder: (_, state) => StudentDetailPage(studentId: state.pathParameters['studentId'] ?? ''),
  ),
];
