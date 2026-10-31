/// Danh sách hằng số tên tuyến điều hướng (`RouteSettings.name`) dùng trong `AppRouter`.
abstract final class AppRoutes {
  static const String root = '/';
  static const String login = '/login';
  static const String profile = '/profile';
  static const String changePassword = '/change-password';
  static const String unsupportedRole = '/unsupported-role';

  // --- Tuyến Phụ huynh & Giáo viên dùng chung / theo tham số ---
  static const String teacherClassrooms = '/classrooms';
  static const String studentList = '/students';
  static const String studentDetail = '/students/detail';
  static const String studentAttendance = '/attendance/student';
  static const String classAttendance = '/attendance/class';
  static const String leaveRequestList = '/attendance/leave-requests';
  static const String createLeaveRequest = '/attendance/leave-requests/create';
  static const String dailyCare = '/daily-care';
  static const String saveCareReport = '/daily-care/save';
  static const String classAnnouncements = '/class-announcements';
  static const String createAnnouncement = '/class-announcements/create';
  static const String pickupList = '/pickups';
  static const String createPickup = '/pickups/create';
  static const String studentTuition = '/tuition/student';
  static const String invoiceDetail = '/tuition/invoice';
  static const String notifications = '/notifications';

  // --- Tuyến mở rộng Giai đoạn P1 (Chat, Yêu cầu sửa hồ sơ, Phản hồi & Đánh giá GV) ---
  static const String chatList = '/chat';
  static const String chatRoom = '/chat/room';
  static const String profileChangeList = '/profile-change';
  static const String createProfileChange = '/profile-change/create';
  static const String parentFeedback = '/parent-feedback';
  static const String createParentFeedback = '/parent-feedback/create';
  static const String teacherEvaluation = '/teacher-evaluation';

  // --- Tuyến mở rộng Giai đoạn P2 (Bảo vệ trực cổng & Chấm công nhân sự) ---
  static const String guardDashboard = '/guard';
  static const String createGuardVisitor = '/guard/visitors/create';
  static const String createGuardIncident = '/guard/incidents/create';
  static const String staffTimekeeping = '/timekeeping/me';
  static const String createTimekeepingCorrection =
      '/timekeeping/corrections/create';

  // --- Tuyến mở rộng Giai đoạn P3 (Thực đơn dinh dưỡng & Nhân sự cá nhân) ---
  static const String weeklyMenu = '/nutrition/menus';
  static const String staffHrOverview = '/hr/me';
  static const String createStaffLeave = '/hr/leave-requests/create';
}
