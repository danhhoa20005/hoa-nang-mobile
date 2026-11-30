import 'package:go_router/go_router.dart';

import 'presentation/pages/payroll_page.dart';
import 'presentation/pages/staff_leave_form_page.dart';
import 'presentation/pages/staff_leave_list_page.dart';

/// Đường dẫn tuyệt đối của feature `staff_payroll`.
abstract final class StaffPayrollPaths {
  static const payroll = '/teacher/payroll';
  static const staffLeave = '/teacher/staff-leave';
  static const staffLeaveNew = '/teacher/staff-leave/new';
}

/// Route toàn màn hình của feature `staff_payroll`.
List<RouteBase> staffPayrollRoutes() => [
  GoRoute(path: StaffPayrollPaths.payroll, builder: (_, _) => const PayrollPage()),
  GoRoute(path: StaffPayrollPaths.staffLeave, builder: (_, _) => const StaffLeaveListPage()),
  GoRoute(path: StaffPayrollPaths.staffLeaveNew, builder: (_, _) => const StaffLeaveFormPage()),
];
