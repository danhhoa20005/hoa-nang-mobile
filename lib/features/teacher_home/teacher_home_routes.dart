import 'package:go_router/go_router.dart';

/// Đường dẫn điều hướng từ màn hình Hôm nay của giáo viên.
abstract final class TeacherHomePaths {
  static const notifications = '/teacher/notifications';
  static const attendance = '/teacher/attendance';
  static const careTab = '/teacher/care';
  static const pickups = '/teacher/pickups';
  static const leaveRequests = '/teacher/leave-requests';
  static const menu = '/teacher/menu';
  static const announcementNew = '/teacher/announcements/new';
  static const timekeeping = '/teacher/timekeeping';
  static const messagesTab = '/teacher/messages';
}

/// Route toàn màn hình của feature `teacher_home` (tab `/teacher/home` do shell quản lý).
List<RouteBase> teacherHomeRoutes() => const [];
