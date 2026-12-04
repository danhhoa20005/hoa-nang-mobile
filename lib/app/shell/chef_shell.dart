import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/kitchen_ops/presentation/pages/chef_home_page.dart';
import '../../features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import '../../features/kitchen_ops/presentation/pages/chef_menus_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../../features/staff_tasks/presentation/pages/staff_tasks_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Đầu bếp / Phụ bếp: Hôm nay / Thực đơn / Kho bếp / Nhiệm vụ / Menu.
///
/// SECURITY: Không hiển thị tab Trò chuyện (`schoolChatRoutes.js` khóa vai trò `chef`).
StatefulShellRoute chefShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final visible = RoleNavRegistry.visibleDestinations(
        role: UserRole.chef,
        user: session?.user,
        tenant: session?.tenant,
      );
      return RoleShellScaffold(
        shell: shell,
        destinations: RoleNavRegistry.shellDestinations(context.l10n, visible),
        visibleBranchIndices: [for (final d in visible) d.branchIndex],
      );
    },
    branches: [
      _branch(AppPaths.chefHome, const TenantModuleGate(module: TenantModules.nutrition, child: ChefHomePage())),
      _branch(AppPaths.chefMenus, const TenantModuleGate(module: TenantModules.nutrition, child: ChefMenusPage())),
      _branch(
        AppPaths.chefInventory,
        const TenantModuleGate(anyOf: RoleNavRegistry.chefInventoryModules, child: ChefInventorySafetyPage()),
      ),
      _branch(
        AppPaths.chefTasks,
        const TenantModuleGate(module: TenantModules.reports, child: StaffTasksPage(embedded: true)),
      ),
      _branch(AppPaths.chefAccount, const AccountPage()),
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
