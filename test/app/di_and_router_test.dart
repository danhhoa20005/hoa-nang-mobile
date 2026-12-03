import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_router.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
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
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_list_bloc.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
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

  test('DI đồ thị đầy đủ: mọi BLoC toàn ứng dụng (7 vai trò) khởi tạo không lỗi và không vòng lặp', () async {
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
      sl<StaffTasksBloc>(),
      sl<PrincipalDashboardBloc>(),
      sl<PrincipalApprovalsBloc>(),
      sl<PrincipalOperationsBloc>(),
      sl<PrincipalReportsBloc>(),
      sl<ChefDailyBloc>(),
      sl<ChefMenusBloc>(),
      sl<ChefSafetyInventoryBloc>(),
      sl<AccountantOverviewBloc>(),
      sl<AccountantTuitionBloc>(),
      sl<AccountantExpensesBloc>(),
      sl<AccountantCashbookBloc>(),
      sl<HrDirectoryBloc>(),
      sl<HrStaffingBloc>(),
      sl<HrAttendanceBloc>(),
      sl<HrPayrollCommsBloc>(),
      sl<GuardDashboardBloc>(),
      sl<GuardGatePickupBloc>(),
      sl<GuardLogsBloc>(),
      sl<GuardSafetyBloc>(),
    ];
    expect(blocs.length, 61);
    for (final b in blocs) {
      await b.close();
    }
  });

  test('GoRouter đăng ký đủ đường dẫn cho tất cả 7 vai trò và không có route trùng lặp', () {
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
    // Không trùng đường dẫn nào trên toàn GoRouter.
    expect(paths.toSet().length, paths.length, reason: 'Phát hiện route trùng: $paths');

    for (final expected in const [
      '/',
      '/login',
      '/unsupported',
      '/module-unavailable',
      '/account/password',
      '/account/profile',
      '/account/profile/edit',
      '/parent/home',
      '/parent/care',
      '/parent/pickup',
      '/parent/messages',
      '/parent/account',
      '/teacher/home',
      '/teacher/class',
      '/teacher/care',
      '/teacher/messages',
      '/teacher/account',
      '/teacher/tasks',
      '/principal/home',
      '/principal/approvals',
      '/principal/operations',
      '/principal/reports',
      '/principal/account',
      '/principal/notifications',
      '/principal/tasks',
      '/principal/announcements',
      '/principal/announcements/new',
      '/principal/timekeeping',
      '/principal/payroll',
      '/principal/staff-leave',
      '/chef/home',
      '/chef/menus',
      '/chef/inventory',
      '/chef/tasks',
      '/chef/account',
      '/chef/notifications',
      '/chef/timekeeping',
      '/chef/payroll',
      '/chef/staff-leave',
      '/chef/staff-leave/new',
      '/accountant/home',
      '/accountant/tuition',
      '/accountant/expenses',
      '/accountant/cashbook',
      '/accountant/account',
      '/accountant/notifications',
      '/accountant/tasks',
      '/accountant/timekeeping',
      '/accountant/payroll',
      '/hr/home',
      '/hr/staffing',
      '/hr/attendance',
      '/hr/payroll',
      '/hr/my-payroll',
      '/hr/account',
      '/hr/notifications',
      '/hr/tasks',
      '/guard/home',
      '/guard/gate',
      '/guard/logs',
      '/guard/safety',
      '/guard/account',
      '/guard/notifications',
      '/guard/tasks',
      '/guard/timekeeping',
    ]) {
      expect(paths, contains(expected), reason: 'Thiếu route $expected');
    }

    // SECURITY: Hiệu trưởng bị backend chặn tạo đơn nghỉ phép nhân sự (POST /hr/leave-requests -> 403).
    expect(paths, isNot(contains('/principal/staff-leave/new')));
  });
}
