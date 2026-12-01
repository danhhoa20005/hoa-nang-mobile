/// Khóa phân hệ (module key) khớp 100% `resolveModuleRequirement` trong
/// `backend/src/saas/middlewares/schoolAuthMiddleware.js:14-77` (nhánh Khoa `74ca36e`).
///
/// SECURITY: Backend luôn là nguồn kiểm quyền cuối cùng (trả 403
/// `MODULE_DISABLED_BY_SUPERADMIN`). Danh sách này giúp UI ẩn mục/không gọi
/// API 403 thừa khi SuperAdmin tắt module cho trường.
abstract final class TenantModules {
  static const students = 'students';
  static const classrooms = 'classrooms';
  static const attendance = 'attendance';
  static const accounts = 'accounts';
  static const dailyCare = 'daily_care';
  static const hr = 'hr';
  static const timekeeping = 'timekeeping';
  static const finance = 'finance';
  static const reports = 'reports';
  static const nutrition = 'nutrition';
  static const notifications = 'notifications';
  static const chat = 'chat';
  static const pickups = 'pickups';
  static const guard = 'guard';
  static const procurement = 'procurement';
  static const feedback = 'feedback';

  /// `/class-communication/care-reports` trên Khoa dùng riêng khóa `'daily_care'`.
  static const careReports = dailyCare;

  /// `/class-communication/announcements` chấp nhận bất kỳ khóa nào trong nhóm này.
  static const List<String> announcementsAnyOf = [dailyCare, chat, notifications];

  /// `/hr/internal/*` (thông báo nội bộ & bảng công tháng) chấp nhận `notifications` hoặc `hr`.
  static const List<String> hrInternalAnyOf = [notifications, hr];

  /// `/student-profile-change-requests` chấp nhận `feedback` hoặc `pickups`.
  static const List<String> profileRequestsAnyOf = [feedback, pickups];
}
