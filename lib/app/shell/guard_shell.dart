import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/guard_ops/presentation/pages/guard_gate_pickup_page.dart';
import '../../features/guard_ops/presentation/pages/guard_home_page.dart';
import '../../features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import '../../features/guard_ops/presentation/pages/guard_visitors_deliveries_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Bảo vệ cổng & Nhân viên hỗ trợ:
/// Trực cổng / Đón trả / Khách / An ninh / Menu.
///
/// SECURITY: Không hiển thị tab Trò chuyện (`schoolChatRoutes.js` khóa vai trò `guard`).
StatefulShellRoute guardShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => RoleShellScaffold(
      shell: shell,
      destinations: const [
        ShellDestination(label: 'Trực cổng', icon: Icons.security_outlined, selectedIcon: Icons.security_rounded),
        ShellDestination(label: 'Đón trả', icon: Icons.how_to_reg_outlined, selectedIcon: Icons.how_to_reg_rounded),
        ShellDestination(
          label: 'Khách',
          icon: Icons.local_shipping_outlined,
          selectedIcon: Icons.local_shipping_rounded,
        ),
        ShellDestination(
          label: 'An ninh',
          icon: Icons.report_problem_outlined,
          selectedIcon: Icons.report_problem_rounded,
        ),
        ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
      ],
    ),
    branches: [
      _branch(AppPaths.guardHome, const GuardHomePage()),
      _branch(
        AppPaths.guardGate,
        const TenantModuleGate(anyOf: [TenantModules.guard, TenantModules.pickups], child: GuardGatePickupPage()),
      ),
      _branch(
        AppPaths.guardLogs,
        const TenantModuleGate(module: TenantModules.guard, child: GuardVisitorsDeliveriesPage()),
      ),
      _branch(
        AppPaths.guardSafety,
        const TenantModuleGate(module: TenantModules.guard, child: GuardIncidentsHandoverPage()),
      ),
      _branch(AppPaths.guardAccount, const AccountPage()),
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
