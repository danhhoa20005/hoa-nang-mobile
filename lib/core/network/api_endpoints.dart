/// Đường dẫn API tương đối dưới `/api/v1`, đã đối chiếu router SaaS.
///
/// NOTE: Xem `docs/02_API_CONTRACT.md` cho trạng thái kiểm chứng từng endpoint.
abstract final class ApiEndpoints {
  // Auth & personal profile
  static const login = '/auth/login';
  static const me = '/auth/me';
  static const meProfile = '/auth/me/profile';
  static const changePassword = '/auth/me/password';
  static const logout = '/auth/logout';
  static const publicMeta = '/multi-school/public-meta';

  // Students & classrooms
  static const students = '/students';
  static String student(String id) => '/students/$id';
  static String studentDailyReports(String id) => '/students/$id/daily-reports';
  static String studentTransferHistory(String id) => '/students/$id/transfer-history';
  static const classrooms = '/classrooms';

  // Attendance & leave
  static String attendanceByStudent(String id) => '/attendance/student/$id';
  static String attendanceByClass(String id) => '/attendance/class/$id';
  static const attendanceBulk = '/attendance/bulk';
  static String attendance(String id) => '/attendance/$id';
  static const leaveRequests = '/attendance/leave-requests';

  // Class communication
  static const careReports = '/class-communication/care-reports';
  static const announcements = '/class-communication/announcements';

  // Pickups
  static const pickups = '/pickups';
  static const pickupStudentsSearch = '/pickups/students-search';
  static const pickupOtp = '/pickups/pickup-otp';
  static String pickupOtpVerify(String id) => '/pickups/pickup-otp/$id/verify';
  static String pickupRoster(String classroomId) => '/pickups/class-roster/$classroomId';
  static const directHandover = '/pickups/direct-handover';
  static String pickupConfirm(String id) => '/pickups/$id/confirm';
  static String pickupCancel(String id) => '/pickups/$id/cancel';
  static String pickupUndo(String id) => '/pickups/$id/undo-handover';

  // Nutrition
  static const menus = '/nutrition/menus';
  static String dietaryAlerts(String classroomId) => '/nutrition/classrooms/$classroomId/dietary-alerts';
  static const mealServingsOperations = '/nutrition/servings/operations';
  static String mealServingReceived(String classroomId) => '/nutrition/servings/operations/$classroomId/received';

  // Finance (parent read-only)
  static String tuitionByStudent(String studentId) => '/finance/tuition/student/$studentId';
  static String invoiceAdjustments(String invoiceId) => '/finance/tuition/$invoiceId/adjustments';
  static String paymentsByInvoice(String invoiceId) => '/finance/payment/invoice/$invoiceId';
  static String receipt(String paymentId) => '/finance/receipt/$paymentId';

  // Chat
  static const chatContacts = '/chat/contacts';
  static const conversations = '/chat/conversations';
  static String conversation(String id) => '/chat/conversations/$id';
  static String conversationMessages(String id) => '/chat/conversations/$id/messages';
  static String conversationMessage(String id, String messageId) => '/chat/conversations/$id/messages/$messageId';
  static String conversationRead(String id) => '/chat/conversations/$id/read';

  // Notifications
  static const notifications = '/notifications';
  static const notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';

  // Feedback & profile changes
  static const parentFeedback = '/parent-feedback';
  static const profileChangeRequests = '/student-profile-change-requests';

  // Teacher work
  static const dashboard = '/reports/dashboard';
  static String classReport(String classroomId) => '/reports/class/$classroomId';
  static const myTimekeeping = '/timekeeping/me';
  static const timekeepingCorrections = '/timekeeping/corrections';
  static const myStaffing = '/hr/my-staffing';
  static const myPayroll = '/hr/my-payroll';
  static const staffLeaveRequests = '/hr/leave-requests';
  static const myStaffLeaveRequests = '/hr/my-leave-requests';
  static const myInternalAnnouncements = '/hr/internal/my-announcements';
  static const myTimesheets = '/hr/internal/my-timesheets';
  static String timesheetRespond(String id) => '/hr/internal/timesheets/$id/respond';
}
