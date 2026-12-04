import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/guard_ops/presentation/pages/guard_gate_pickup_page.dart';
import '../../features/guard_ops/presentation/pages/guard_home_page.dart';
import '../../features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import '../../features/guard_ops/presentation/pages/guard_visitors_deliveries_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Bảo vệ cổng & Nhân viên hỗ trợ:
/// - Bảo vệ trực cổng (`security`): Trực cổng / Đón trả / Khách / An ninh / Menu (theo `enabledModules`).
/// - Nhân viên hỗ trợ (`nurse`, `cleaner`, `maintenance`, `driver`): ẩn 3 tab an ninh cổng,
///   chỉ hiển thị Tab 0 (`Không gian`) và Tab 4 (`Menu`) qua `RoleNavRegistry`.
///
/// SECURITY: Không hiển thị tab Trò chuyện (`schoolChatRoutes.js` khóa vai trò `guard`).
StatefulShellRoute guardShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final user = session?.user;
      final isSupportStaff = user?.isNonSecuritySupportStaff ?? false;
      final visible = RoleNavRegistry.visibleDestinations(role: UserRole.guard, user: user, tenant: session?.tenant);
      return RoleShellScaffold(
        key: ValueKey(isSupportStaff ? 'guard-support' : 'guard-security'),
        shell: shell,
        destinations: RoleNavRegistry.shellDestinations(context.l10n, visible),
        visibleBranchIndices: [for (final d in visible) d.branchIndex],
      );
    },
    branches: [
      _branch(AppPaths.guardHome, const _GuardHomeBranchPage()),
      _branch(
        AppPaths.guardGate,
        const TenantModuleGate(anyOf: RoleNavRegistry.guardGateModules, child: GuardGatePickupPage()),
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

/// Khóa `/guard/home` theo `TenantModules.guard` cho bảo vệ trực cổng,
/// đồng thời giữ nguyên không gian cho nhân viên hỗ trợ không trực cổng.
class _GuardHomeBranchPage extends StatelessWidget {
  const _GuardHomeBranchPage();

  @override
  Widget build(BuildContext context) {
    final session = watchAuthSessionForShell(context);
    if (session?.user.isNonSecuritySupportStaff ?? false) {
      return const GuardHomePage();
    }
    return const TenantModuleGate(module: TenantModules.guard, child: GuardHomePage());
  }
}

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (_, state) => NoTransitionPage(key: state.pageKey, child: page),
    ),
  ],
);
