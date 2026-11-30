/// Khóa phân hệ (module key) khớp `resolveModuleKeyFromBaseUrl` trong
/// `backend/src/saas/middlewares/schoolAuthMiddleware.js:16-35`.
///
/// SECURITY: Backend luôn là nguồn kiểm quyền cuối cùng (trả 403
/// `MODULE_DISABLED_BY_SUPERADMIN`). Danh sách này giúp UI ẩn mục/không gọi
/// API 403 thừa khi SuperAdmin tắt module cho trường.
abstract final class TenantModules {
  static const students = 'students';
  static const classrooms = 'classrooms';
  static const attendance = 'attendance';
  static const dailyCare = 'daily_care';
  static const hr = 'hr';
  static const timekeeping = 'timekeeping';
  static const finance = 'finance';
  static const reports = 'reports';
  static const nutrition = 'nutrition';
  static const notifications = 'notifications';

  /// Lưu ý backend: cả `/chat/*` lẫn `/class-communication/*` (sổ chăm sóc &
  /// thông báo lớp) đều đi qua khóa `'chat'`.
  static const chat = 'chat';
  static const pickups = 'pickups';

  /// Lưu ý backend: cả `/parent-feedback` lẫn `/student-profile-change-requests`
  /// đều đi qua khóa `'feedback'`.
  static const feedback = 'feedback';
}
