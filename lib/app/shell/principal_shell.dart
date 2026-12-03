import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/principal_ops/presentation/pages/principal_approvals_page.dart';
import '../../features/principal_ops/presentation/pages/principal_home_page.dart';
import '../../features/principal_ops/presentation/pages/principal_operations_page.dart';
import '../../features/principal_ops/presentation/pages/principal_reports_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Ban Giám hiệu (Hiệu trưởng / Phó Hiệu trưởng):
/// Tổng quan / Phê duyệt / Điều hành / Báo cáo / Menu.
StatefulShellRoute principalShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => RoleShellScaffold(
      shell: shell,
      destinations: const [
        ShellDestination(label: 'Tổng quan', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded),
        ShellDestination(label: 'Phê duyệt', icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check_rounded),
        ShellDestination(label: 'Điều hành', icon: Icons.domain_outlined, selectedIcon: Icons.domain_rounded),
        ShellDestination(label: 'Báo cáo', icon: Icons.assessment_outlined, selectedIcon: Icons.assessment_rounded),
        ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
      ],
    ),
    branches: [
      _branch(AppPaths.principalHome, const PrincipalHomePage()),
      _branch(
        AppPaths.principalApprovals,
        const TenantModuleGate(
          anyOf: [
            TenantModules.finance,
            TenantModules.hr,
            TenantModules.timekeeping,
            TenantModules.nutrition,
            TenantModules.procurement,
            TenantModules.attendance,
            TenantModules.feedback,
            TenantModules.pickups,
          ],
          child: PrincipalApprovalsPage(),
        ),
      ),
      _branch(
        AppPaths.principalOperations,
        const TenantModuleGate(
          anyOf: [
            TenantModules.classrooms,
            TenantModules.students,
            TenantModules.attendance,
            TenantModules.feedback,
            TenantModules.pickups,
            TenantModules.guard,
          ],
          child: PrincipalOperationsPage(),
        ),
      ),
      _branch(
        AppPaths.principalReports,
        const TenantModuleGate(
          anyOf: [
            TenantModules.reports,
            TenantModules.finance,
            TenantModules.attendance,
            TenantModules.nutrition,
            TenantModules.guard,
          ],
          child: PrincipalReportsPage(),
        ),
      ),
      _branch(AppPaths.principalAccount, const AccountPage()),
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
