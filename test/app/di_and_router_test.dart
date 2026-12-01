import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_router.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/bloc/change_password_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_list_bloc.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_list_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/internal_notices_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_staffing_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_receipt_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(const {});
    await sl.reset();
    await configureDependencies(
      AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5055/api/v1'),
      tokenStorage: InMemoryTokenStorage(),
      networkInfo: _AlwaysOnline(),
    );
  });

  tearDown(sl.reset);

  test('DI đồ thị đầy đủ: mọi BLoC toàn ứng dụng khởi tạo không lỗi và không vòng lặp', () async {
    final blocs = [
      sl<AuthBloc>(),
      sl<ChangePasswordBloc>(),
      sl<SettingsBloc>(),
      sl<ChildSelectorBloc>(),
      sl<ClassSelectorBloc>(),
      sl<ParentHomeBloc>(),
      sl<TeacherHomeBloc>(),
      sl<ParentAttendanceBloc>(),
      sl<TeacherAttendanceBloc>(),
      sl<ClassStudentsBloc>(),
      sl<StudentDetailBloc>(),
      sl<ParentCareBloc>(),
      sl<TeacherCareBloc>(),
      sl<StudentDailyReportBloc>(),
      sl<ParentPickupBloc>(),
      sl<CreatePickupBloc>(),
      sl<TeacherPickupBloc>(),
      sl<LeaveRequestListBloc>(),
      sl<LeaveRequestFormBloc>(),
      sl<TuitionListBloc>(),
      sl<TuitionDetailBloc>(),
      sl<TuitionReceiptBloc>(),
      sl<FeedbackListBloc>(),
      sl<FeedbackFormBloc>(),
      sl<StudentHealthBloc>(),
      sl<NutritionBloc>(),
      sl<ProfileRequestsBloc>(),
      sl<ProfileRequestFormBloc>(),
      sl<ConversationsBloc>(),
      sl<ChatContactsBloc>(),
      sl<ChatThreadBloc>(),
      sl<NotificationsBloc>(),
      sl<AnnouncementsBloc>(),
      sl<AnnouncementFormBloc>(),
      sl<MyTimekeepingBloc>(),
      sl<MyStaffingBloc>(),
      sl<MyTimesheetsBloc>(),
      sl<InternalNoticesBloc>(),
      sl<MyPayrollBloc>(),
      sl<StaffLeaveListBloc>(),
      sl<StaffLeaveFormBloc>(),
    ];
    expect(blocs.length, 41);
    for (final b in blocs) {
      await b.close();
    }
  });

  test('GoRouter đăng ký đủ toàn bộ đường dẫn ứng dụng không trùng lặp', () {
    final router = createRouter(sl<AuthBloc>());
    addTearDown(router.dispose);

    final paths = <String>[];
    void collect(List<RouteBase> routes) {
      for (final r in routes) {
        if (r is GoRoute) {
          paths.add(r.path);
          collect(r.routes);
        } else if (r is StatefulShellRoute) {
          for (final b in r.branches) {
            collect(b.routes);
          }
        }
      }
    }

    collect(router.configuration.routes);
    // Không trùng đường dẫn nào.
    expect(paths.toSet().length, paths.length, reason: 'Phát hiện route trùng: $paths');
    // Kiểm tra các đường dẫn cốt lõi hai vai trò đều được đăng ký.
    for (final expected in const [
      '/',
      '/login',
      '/unsupported',
      '/account/password',
      '/parent/home',
      '/parent/care',
      '/parent/pickup',
      '/parent/messages',
      '/parent/account',
      '/parent/attendance',
      '/parent/leave-requests',
      '/parent/leave-requests/new',
      '/parent/pickups/new',
      '/parent/tuition',
      '/parent/tuition/:invoiceId',
      '/parent/health',
      '/parent/profile',
      '/parent/menu',
      '/parent/feedback',
      '/parent/feedback/new',
      '/parent/profile-requests',
      '/parent/profile-requests/new',
      '/parent/notifications',
      '/parent/announcements',
      '/parent/contacts',
      '/parent/messages/:conversationId',
      '/parent/privacy',
      '/teacher/home',
      '/teacher/class',
      '/teacher/care',
      '/teacher/care/history',
      '/teacher/messages',
      '/teacher/account',
      '/teacher/attendance',
      '/teacher/students/:studentId',
      '/teacher/leave-requests',
      '/teacher/pickups',
      '/teacher/menu',
      '/teacher/notifications',
      '/teacher/announcements',
      '/teacher/announcements/new',
      '/teacher/contacts',
      '/teacher/messages/:conversationId',
      '/teacher/timekeeping',
      '/teacher/schedule',
      '/teacher/timesheets',
      '/teacher/internal-notices',
      '/teacher/payroll',
      '/teacher/staff-leave',
      '/teacher/staff-leave/new',
      '/teacher/privacy',
    ]) {
      expect(paths, contains(expected), reason: 'Thiếu route $expected');
    }
  });
}
