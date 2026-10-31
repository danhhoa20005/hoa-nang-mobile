/// Tập hợp toàn bộ đường dẫn API chuẩn đối chiếu từ nhánh `feature/teacher-student-import`
/// của máy chủ `Loc5783/school-management-api`.
abstract final class ApiEndpoints {
  // --- Xác thực & Phiên (/api/auth) ---
  static const String login = '/api/auth/login';
  static const String me = '/api/auth/me';
  static const String changeMyPassword = '/api/auth/me/password';

  // --- Lớp học (/api/classrooms) ---
  static const String classrooms = '/api/classrooms';
  static String classroomById(String id) => '/api/classrooms/$id';

  // --- Học sinh & Sổ chăm sóc cá nhân (/api/students) ---
  static const String students = '/api/students';
  static String studentById(String id) => '/api/students/$id';
  static String studentDailyReports(String id) =>
      '/api/students/$id/daily-reports';
  static String studentTransferHistory(String id) =>
      '/api/students/$id/transfer-history';

  // --- Điểm danh & Đơn xin nghỉ (/api/attendance) ---
  static const String attendance = '/api/attendance';
  static const String bulkAttendance = '/api/attendance/bulk';
  static String attendanceById(String id) => '/api/attendance/$id';
  static String attendanceByStudent(String studentId) =>
      '/api/attendance/student/$studentId';
  static String attendanceByClass(String classroomId) =>
      '/api/attendance/class/$classroomId';
  static const String leaveRequests = '/api/attendance/leave-requests';

  // --- Thông báo lớp & Sổ chăm sóc lớp (/api/class-communication) ---
  static const String classAnnouncements =
      '/api/class-communication/announcements';
  static const String classCareReports =
      '/api/class-communication/care-reports';

  // --- Đón trẻ (/api/pickups) ---
  static const String pickups = '/api/pickups';
  static String cancelPickup(String id) => '/api/pickups/$id/cancel';
  static String confirmPickup(String id) => '/api/pickups/$id/confirm';

  // --- Học phí chỉ đọc (/api/finance) ---
  static String tuitionByStudent(String studentId) =>
      '/api/finance/tuition/student/$studentId';
  static String paymentsByInvoice(String invoiceId) =>
      '/api/finance/payment/invoice/$invoiceId';
  static String adjustmentsByInvoice(String invoiceId) =>
      '/api/finance/tuition/$invoiceId/adjustments';
  static String receiptByPayment(String paymentId) =>
      '/api/finance/receipt/$paymentId';

  // --- Thông báo cá nhân (/api/notifications) ---
  static const String notifications = '/api/notifications';
  static const String markAllNotificationsRead = '/api/notifications/read-all';
  static String markNotificationRead(String id) =>
      '/api/notifications/$id/read';

  // --- P1-01: Nhắn tin Phụ huynh - Giáo viên (/api/chat) ---
  static const String chatContacts = '/api/chat/contacts';
  static const String chatUnread = '/api/chat/unread';
  static const String chatConversations = '/api/chat/conversations';
  static String chatConversationById(String id) =>
      '/api/chat/conversations/$id';
  static String chatMessages(String conversationId) =>
      '/api/chat/conversations/$conversationId/messages';
  static String markChatConversationRead(String conversationId) =>
      '/api/chat/conversations/$conversationId/read';

  // --- P1-02: Yêu cầu chỉnh sửa hồ sơ học sinh (/api/student-profile-change-requests) ---
  static const String studentProfileChangeRequests =
      '/api/student-profile-change-requests';

  // --- P1-03: Phản hồi Phụ huynh & Đánh giá Giáo viên (/api/parent-feedback, /api/parent-teacher-evaluations) ---
  static const String parentFeedback = '/api/parent-feedback';
  static const String parentTeacherEvaluationContext =
      '/api/parent-teacher-evaluations/context';
  static const String parentTeacherEvaluations =
      '/api/parent-teacher-evaluations';

  // --- P2-01: Bảo vệ trực cổng (/api/guard) ---
  static const String guardDashboard = '/api/guard/dashboard';
  static const String guardVisitors = '/api/guard/visitors';
  static String guardVisitorCheckOut(String id) =>
      '/api/guard/visitors/$id/check-out';
  static const String guardIncidents = '/api/guard/incidents';

  // --- P2-02: Chấm công nội bộ (/api/timekeeping) ---
  static const String myTimekeeping = '/api/timekeeping/me';
  static const String manualCheckIn = '/api/timekeeping/check-in';
  static const String timekeepingCorrections = '/api/timekeeping/corrections';

  // --- P3-01: Thực đơn tuần & Cảnh báo dị ứng lớp học (/api/nutrition) ---
  static const String nutritionMenus = '/api/nutrition/menus';
  static String nutritionMenuById(String id) => '/api/nutrition/menus/$id';
  static String classroomDietaryAlerts(String classroomId) =>
      '/api/nutrition/classrooms/$classroomId/dietary-alerts';

  // --- P3-02: Hồ sơ nghỉ phép & Phiếu lương cá nhân (/api/hr) ---
  static const String myStaffLeaveRequests = '/api/hr/my-leave-requests';
  static const String createStaffLeaveRequest = '/api/hr/leave-requests';
  static const String myPayroll = '/api/hr/my-payroll';
}
