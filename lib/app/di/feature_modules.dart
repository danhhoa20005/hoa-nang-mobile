import 'package:get_it/get_it.dart';

import '../../features/announcements/announcements_module.dart';
import '../../features/attendance/attendance_module.dart';
import '../../features/auth/auth_module.dart';
import '../../features/chat/chat_module.dart';
import '../../features/classrooms/classrooms_module.dart';
import '../../features/daily_care/daily_care_module.dart';
import '../../features/feedback/feedback_module.dart';
import '../../features/health/health_module.dart';
import '../../features/leave_requests/leave_requests_module.dart';
import '../../features/notifications/notifications_module.dart';
import '../../features/nutrition/nutrition_module.dart';
import '../../features/parent_home/parent_home_module.dart';
import '../../features/personal_profile/personal_profile_module.dart';
import '../../features/pickups/pickups_module.dart';
import '../../features/profile_requests/profile_requests_module.dart';
import '../../features/settings/settings_module.dart';
import '../../features/staff_payroll/staff_payroll_module.dart';
import '../../features/staff_timekeeping/staff_timekeeping_module.dart';
import '../../features/students/students_module.dart';
import '../../features/teacher_home/teacher_home_module.dart';
import '../../features/tuition/tuition_module.dart';

/// Đăng ký toàn bộ module feature. Mỗi feature tự quản lý `*_module.dart`.
void registerFeatureModules(GetIt sl) {
  registerAuthModule(sl);
  registerStudentsModule(sl);
  registerClassroomsModule(sl);
  registerSettingsModule(sl);
  registerPersonalProfileModule(sl);
  registerParentHomeModule(sl);
  registerTeacherHomeModule(sl);
  registerAttendanceModule(sl);
  registerDailyCareModule(sl);
  registerLeaveRequestsModule(sl);
  registerPickupsModule(sl);
  registerNutritionModule(sl);
  registerTuitionModule(sl);
  registerHealthModule(sl);
  registerChatModule(sl);
  registerNotificationsModule(sl);
  registerAnnouncementsModule(sl);
  registerFeedbackModule(sl);
  registerProfileRequestsModule(sl);
  registerStaffTimekeepingModule(sl);
  registerStaffPayrollModule(sl);
}
