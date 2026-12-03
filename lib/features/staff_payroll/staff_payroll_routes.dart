import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/payroll_page.dart';
import 'presentation/pages/staff_leave_form_page.dart';
import 'presentation/pages/staff_leave_list_page.dart';

export '../../app/router/app_paths.dart' show StaffPayrollPaths;

/// Route toàn màn hình của feature `staff_payroll` cho mọi vai trò nhân sự.
///
/// SECURITY: Backend (`hrController.js:1250`) chặn `principal` gọi `POST /hr/leave-requests`,
/// nên chỉ đăng ký route tạo đơn mới cho các vai trò có `role.canSubmitStaffLeave`.
List<RouteBase> staffPayrollRoutes() => [
  for (final role in AppPaths.staffRoles) ...[
    GoRoute(path: StaffPayrollPaths.payrollFor(role), builder: (_, _) => const PayrollPage()),
    GoRoute(path: StaffPayrollPaths.staffLeaveFor(role), builder: (_, _) => const StaffLeaveListPage()),
    if (role.canSubmitStaffLeave)
      GoRoute(path: StaffPayrollPaths.staffLeaveNewFor(role), builder: (_, _) => const StaffLeaveFormPage()),
  ],
];
