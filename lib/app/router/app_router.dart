import 'package:flutter/material.dart';
import '../../features/attendance/presentation/pages/class_attendance_page.dart';
import '../../features/attendance/presentation/pages/create_leave_request_page.dart';
import '../../features/attendance/presentation/pages/leave_request_list_page.dart';
import '../../features/attendance/presentation/pages/student_attendance_page.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/unsupported_role_page.dart';
import '../../features/chat/presentation/pages/chat_list_page.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';
import '../../features/classrooms/presentation/pages/teacher_classrooms_page.dart';
import '../../features/daily_care/presentation/pages/class_announcements_page.dart';
import '../../features/daily_care/presentation/pages/create_announcement_page.dart';
import '../../features/daily_care/presentation/pages/daily_care_page.dart';
import '../../features/daily_care/presentation/pages/save_care_report_page.dart';
import '../../features/feedback/presentation/pages/create_parent_feedback_page.dart';
import '../../features/feedback/presentation/pages/parent_feedback_page.dart';
import '../../features/feedback/presentation/pages/teacher_evaluation_page.dart';
import '../../features/guard/presentation/pages/create_incident_page.dart';
import '../../features/guard/presentation/pages/create_visitor_page.dart';
import '../../features/guard/presentation/pages/guard_dashboard_page.dart';
import '../../features/notifications/presentation/pages/notification_list_page.dart';
import '../../features/nutrition/presentation/pages/weekly_menu_page.dart';
import '../../features/pickup/domain/entities/pickup_record.dart';
import '../../features/pickup/presentation/pages/create_pickup_page.dart';
import '../../features/pickup/presentation/pages/pickup_list_page.dart';
import '../../features/profile_change/presentation/pages/create_profile_change_page.dart';
import '../../features/profile_change/presentation/pages/profile_change_list_page.dart';
import '../../features/staff_hr/presentation/pages/create_staff_leave_page.dart';
import '../../features/staff_hr/presentation/pages/staff_hr_overview_page.dart';
import '../../features/students/domain/entities/student_summary.dart';
import '../../features/students/presentation/pages/student_detail_page.dart';
import '../../features/students/presentation/pages/student_list_page.dart';
import '../../features/timekeeping/presentation/pages/create_timekeeping_correction_page.dart';
import '../../features/timekeeping/presentation/pages/staff_timekeeping_page.dart';
import '../../features/tuition/domain/entities/tuition_invoice.dart';
import '../../features/tuition/presentation/pages/invoice_detail_page.dart';
import '../../features/tuition/presentation/pages/student_tuition_page.dart';
import 'app_routes.dart';
import 'role_landing_page.dart';

/// Bộ điều hướng trung tâm của ứng dụng thông qua `onGenerateRoute` (`MaterialPageRoute`).
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments is Map<String, dynamic>
        ? settings.arguments as Map<String, dynamic>
        : const <String, dynamic>{};

    final studentId = (args['studentId'] ?? '').toString();
    final studentName = (args['studentName'] ?? 'Học sinh').toString();

    final Widget page = switch (settings.name) {
      AppRoutes.root => const RoleLandingPage(),
      AppRoutes.login => const LoginPage(),
      AppRoutes.profile => const ProfilePage(),
      AppRoutes.changePassword => const ChangePasswordPage(),
      AppRoutes.unsupportedRole => const UnsupportedRolePage(),
      AppRoutes.teacherClassrooms => const TeacherClassroomsPage(),
      AppRoutes.studentList => StudentListPage(
        classroomId: args['classroomId'] as String?,
        className: args['className'] as String?,
        canEditTeacherNote: args['canEditTeacherNote'] as bool? ?? false,
      ),
      AppRoutes.studentDetail => StudentDetailPage(
        studentId: studentId,
        studentName: args['studentName'] as String?,
        canEditTeacherNote: args['canEditTeacherNote'] as bool? ?? false,
      ),
      AppRoutes.studentAttendance => StudentAttendancePage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.classAttendance => ClassAttendancePage(
        classroomId: (args['classroomId'] ?? '').toString(),
        className: (args['className'] ?? '').toString(),
        students: args['students'] is List<StudentSummary>
            ? args['students'] as List<StudentSummary>
            : const [],
      ),
      AppRoutes.leaveRequestList => LeaveRequestListPage(
        studentId: args['studentId'] as String?,
        studentName: args['studentName'] as String?,
      ),
      AppRoutes.createLeaveRequest => CreateLeaveRequestPage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.dailyCare => DailyCarePage(
        studentId: args['studentId'] as String?,
        studentName: args['studentName'] as String?,
        classroomId: args['classroomId'] as String?,
        className: args['className'] as String?,
        canEdit: args['canEdit'] as bool? ?? false,
      ),
      AppRoutes.saveCareReport => SaveCareReportPage(
        classroomId: (args['classroomId'] ?? '').toString(),
        className: (args['className'] ?? '').toString(),
        studentId: args['studentId'] as String?,
        studentName: args['studentName'] as String?,
      ),
      AppRoutes.classAnnouncements => ClassAnnouncementsPage(
        classroomId: args['classroomId'] as String?,
        className: args['className'] as String?,
        canCreate: args['canCreate'] as bool? ?? false,
      ),
      AppRoutes.createAnnouncement => CreateAnnouncementPage(
        classroomId: (args['classroomId'] ?? '').toString(),
        className: (args['className'] ?? '').toString(),
      ),
      AppRoutes.pickupList => PickupListPage(
        studentId: args['studentId'] as String?,
        studentName: args['studentName'] as String?,
        classroomId: args['classroomId'] as String?,
        className: args['className'] as String?,
        canConfirm: args['canConfirm'] as bool? ?? false,
        pickers: args['pickers'] is List<PickupPickerCandidate>
            ? args['pickers'] as List<PickupPickerCandidate>
            : const [],
      ),
      AppRoutes.createPickup => CreatePickupPage(
        studentId: studentId,
        studentName: studentName,
        pickers: args['pickers'] is List<PickupPickerCandidate>
            ? args['pickers'] as List<PickupPickerCandidate>
            : const [],
      ),
      AppRoutes.studentTuition => StudentTuitionPage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.invoiceDetail when settings.arguments is TuitionInvoice =>
        InvoiceDetailPage(invoice: settings.arguments as TuitionInvoice),
      AppRoutes.invoiceDetail when args['invoice'] is TuitionInvoice =>
        InvoiceDetailPage(invoice: args['invoice'] as TuitionInvoice),
      AppRoutes.notifications => const NotificationListPage(),
      AppRoutes.chatList => const ChatListPage(),
      AppRoutes.chatRoom => ChatRoomPage(
        conversationId: (args['conversationId'] ?? '').toString(),
        peerName: (args['peerName'] ?? 'Trò chuyện').toString(),
        studentName: args['studentName'] as String?,
      ),
      AppRoutes.profileChangeList => ProfileChangeListPage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.createProfileChange => CreateProfileChangePage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.parentFeedback => ParentFeedbackPage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.createParentFeedback => CreateParentFeedbackPage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.teacherEvaluation => TeacherEvaluationPage(
        studentId: studentId,
        studentName: studentName,
      ),
      AppRoutes.guardDashboard => const GuardDashboardPage(),
      AppRoutes.createGuardVisitor => const CreateVisitorPage(),
      AppRoutes.createGuardIncident => const CreateIncidentPage(),
      AppRoutes.staffTimekeeping => const StaffTimekeepingPage(),
      AppRoutes.createTimekeepingCorrection =>
        const CreateTimekeepingCorrectionPage(),
      AppRoutes.weeklyMenu => WeeklyMenuPage(
        classroomId: args['classroomId'] as String?,
        className: args['className'] as String?,
        includeDietaryAlerts: args['includeDietaryAlerts'] as bool? ?? false,
      ),
      AppRoutes.staffHrOverview => const StaffHrOverviewPage(),
      AppRoutes.createStaffLeave => CreateStaffLeavePage(
        employeeId: (args['employeeId'] ?? '').toString(),
        employeeName: (args['employeeName'] ?? 'Nhân sự').toString(),
      ),
      _ => const RoleLandingPage(),
    };

    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
  }
}
