import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/hr_ops/presentation/pages/hr_attendance_biometrics_page.dart';
import '../../features/hr_ops/presentation/pages/hr_home_page.dart';
import '../../features/hr_ops/presentation/pages/hr_payroll_comms_page.dart';
import '../../features/hr_ops/presentation/pages/hr_staffing_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Nhân sự (HR) 5 tab: Nhân sự / Phân công / Chấm công / Lương / Menu.
StatefulShellRoute hrShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      return RoleShellScaffold(
        shell: shell,
        destinations: const [
          ShellDestination(label: 'Nhân sự', icon: Icons.badge_outlined, selectedIcon: Icons.badge_rounded),
          ShellDestination(label: 'Phân công', icon: Icons.groups_outlined, selectedIcon: Icons.groups_rounded),
          ShellDestination(
            label: 'Chấm công',
            icon: Icons.fingerprint_outlined,
            selectedIcon: Icons.fingerprint_rounded,
          ),
          ShellDestination(label: 'Lương', icon: Icons.payments_outlined, selectedIcon: Icons.payments_rounded),
          ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
        ],
      );
    },
    branches: [
      _branch(
        AppPaths.hrHome,
        const TenantModuleGate(anyOf: [TenantModules.hr, TenantModules.accounts], child: HrHomePage()),
      ),
      _branch(
        AppPaths.hrStaffing,
        const TenantModuleGate(
          anyOf: [TenantModules.hr, TenantModules.classrooms, TenantModules.students],
          child: HrStaffingPage(),
        ),
      ),
      _branch(
        AppPaths.hrAttendance,
        const TenantModuleGate(
          anyOf: [TenantModules.timekeeping, TenantModules.hr],
          child: HrAttendanceBiometricsPage(),
        ),
      ),
      _branch(
        AppPaths.hrPayroll,
        const TenantModuleGate(anyOf: [TenantModules.hr, TenantModules.notifications], child: HrPayrollCommsPage()),
      ),
      _branch(AppPaths.hrAccount, const AccountPage()),
    ],
  );
}

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (_, state) => NoTransitionPage(key: state.pageKey, child: page),
    ),
  ],
);
