import '../../features/auth/domain/entities/auth_entities.dart';

/// Đường dẫn điều hướng cấp ứng dụng và mọi feature (tập trung một nguồn sự thật
/// để tránh chu trình import `*_routes.dart ↔ *_page.dart` và chuỗi đường dẫn rải rác).
abstract final class AppPaths {
  static const splash = '/';
  static const login = '/login';
  static const unsupportedRole = '/unsupported';
  static const changePassword = '/account/password';
  static const personalProfile = '/account/profile';

  static const parentPrefix = '/parent';
  static const teacherPrefix = '/teacher';

  static const parentHome = '/parent/home';
  static const parentCare = '/parent/care';
  static const parentPickup = '/parent/pickup';
  static const parentMessages = '/parent/messages';
  static const parentAccount = '/parent/account';

  static const teacherHome = '/teacher/home';
  static const teacherClass = '/teacher/class';
  static const teacherCare = '/teacher/care';
  static const teacherMessages = '/teacher/messages';
  static const teacherAccount = '/teacher/account';

  static String prefixFor(UserRole role) => role == UserRole.teacher ? teacherPrefix : parentPrefix;

  static String homeFor(UserRole role) => role == UserRole.teacher ? teacherHome : parentHome;

  /// Ghép đường dẫn theo vai trò: `forRole(parent, '/notifications')` → `/parent/notifications`.
  static String forRole(UserRole role, String suffix) => '${prefixFor(role)}$suffix';
}

/// Đường dẫn của feature trò chuyện.
abstract final class ChatPaths {
  static const parentContacts = '/parent/contacts';
  static const teacherContacts = '/teacher/contacts';
  static const parentThreadPattern = '/parent/messages/:conversationId';
  static const teacherThreadPattern = '/teacher/messages/:conversationId';

  static String contactsFor(UserRole role) => role == UserRole.teacher ? teacherContacts : parentContacts;
  static String parentThread(String conversationId) => '/parent/messages/$conversationId';
  static String teacherThread(String conversationId) => '/teacher/messages/$conversationId';
  static String threadFor(UserRole role, String conversationId) =>
      role == UserRole.teacher ? teacherThread(conversationId) : parentThread(conversationId);
}

/// Đường dẫn của feature thông báo lớp.
abstract final class AnnouncementsPaths {
  static const parentList = '/parent/announcements';
  static const teacherList = '/teacher/announcements';
  static const teacherNew = '/teacher/announcements/new';

  static String forRole(UserRole role) => role == UserRole.teacher ? teacherList : parentList;
}

/// Đường dẫn của feature `classrooms`.
abstract final class ClassroomsPaths {
  static const studentDetailPattern = '/teacher/students/:studentId';
  static String studentDetail(String studentId) => '/teacher/students/$studentId';
  static const teacherContacts = '/teacher/contacts';
  static const teacherAttendance = '/teacher/attendance';
}

/// Đường dẫn của feature `attendance`.
abstract final class AttendancePaths {
  static const parent = '/parent/attendance';
  static const teacher = '/teacher/attendance';
  static const parentLeaveRequestNew = '/parent/leave-requests/new';
}

/// Đường dẫn của feature góp ý.
abstract final class FeedbackPaths {
  static const parentList = '/parent/feedback';
  static const parentNew = '/parent/feedback/new';
}

/// Đường dẫn của feature `profile_requests`.
abstract final class ProfileRequestsPaths {
  static const list = '/parent/profile-requests';
  static const create = '/parent/profile-requests/new';
}

/// Đường dẫn của feature đơn xin nghỉ.
abstract final class LeaveRequestsPaths {
  static const parentList = '/parent/leave-requests';
  static const parentNew = '/parent/leave-requests/new';
  static const teacherList = '/teacher/leave-requests';
}

/// Đường dẫn của feature `staff_payroll`.
abstract final class StaffPayrollPaths {
  static const payroll = '/teacher/payroll';
  static const staffLeave = '/teacher/staff-leave';
  static const staffLeaveNew = '/teacher/staff-leave/new';
}

/// Đường dẫn của feature học phí.
abstract final class TuitionPaths {
  static const parentList = '/parent/tuition';
  static const parentDetailPattern = '/parent/tuition/:invoiceId';
  static String parentDetail(String invoiceId) => '/parent/tuition/$invoiceId';
}

/// Đường dẫn của feature thông báo.
abstract final class NotificationsPaths {
  static const parent = '/parent/notifications';
  static const teacher = '/teacher/notifications';

  static String forRole(UserRole role) => role == UserRole.teacher ? teacher : parent;
}
