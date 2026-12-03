import 'package:go_router/go_router.dart';

import '../../features/accounting_ops/accounting_ops_routes.dart';
import '../../features/announcements/announcements_routes.dart';
import '../../features/attendance/attendance_routes.dart';
import '../../features/chat/chat_routes.dart';
import '../../features/classrooms/classrooms_routes.dart';
import '../../features/daily_care/daily_care_routes.dart';
import '../../features/feedback/feedback_routes.dart';
import '../../features/guard_ops/guard_ops_routes.dart';
import '../../features/health/health_routes.dart';
import '../../features/hr_ops/hr_ops_routes.dart';
import '../../features/kitchen_ops/kitchen_ops_routes.dart';
import '../../features/leave_requests/leave_requests_routes.dart';
import '../../features/notifications/notifications_routes.dart';
import '../../features/nutrition/nutrition_routes.dart';
import '../../features/parent_home/parent_home_routes.dart';
import '../../features/personal_profile/personal_profile_routes.dart';
import '../../features/pickups/pickups_routes.dart';
import '../../features/principal_ops/principal_ops_routes.dart';
import '../../features/profile_requests/profile_requests_routes.dart';
import '../../features/settings/settings_routes.dart';
import '../../features/staff_payroll/staff_payroll_routes.dart';
import '../../features/staff_tasks/staff_tasks_routes.dart';
import '../../features/staff_timekeeping/staff_timekeeping_routes.dart';
import '../../features/teacher_home/teacher_home_routes.dart';
import '../../features/tuition/tuition_routes.dart';

/// Gom route toàn màn hình của các feature (đặt trên root navigator).
List<RouteBase> featureRoutes() => [
  ...parentHomeRoutes(),
  ...teacherHomeRoutes(),
  ...classroomsRoutes(),
  ...settingsRoutes(),
  ...personalProfileRoutes(),
  ...attendanceRoutes(),
  ...dailyCareRoutes(),
  ...leaveRequestsRoutes(),
  ...pickupsRoutes(),
  ...nutritionRoutes(),
  ...tuitionRoutes(),
  ...healthRoutes(),
  ...chatRoutes(),
  ...notificationsRoutes(),
  ...announcementsRoutes(),
  ...feedbackRoutes(),
  ...profileRequestsRoutes(),
  ...staffTimekeepingRoutes(),
  ...staffPayrollRoutes(),
  ...staffTasksRoutes(),
  ...principalOpsRoutes(),
  ...kitchenOpsRoutes(),
  ...accountingOpsRoutes(),
  ...hrOpsRoutes(),
  ...guardOpsRoutes(),
];
