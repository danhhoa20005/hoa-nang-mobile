import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/kitchen_ops/presentation/pages/chef_home_page.dart';
import '../../features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import '../../features/kitchen_ops/presentation/pages/chef_menus_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../../features/staff_tasks/presentation/pages/staff_tasks_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Đầu bếp / Phụ bếp: Hôm nay / Thực đơn / Kho bếp / Nhiệm vụ / Menu.
///
/// SECURITY: Không hiển thị tab Trò chuyện (`schoolChatRoutes.js` khóa vai trò `chef`).
StatefulShellRoute chefShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      return RoleShellScaffold(
        shell: shell,
        destinations: const [
          ShellDestination(
            label: 'Hôm nay',
            icon: Icons.soup_kitchen_outlined,
            selectedIcon: Icons.soup_kitchen_rounded,
          ),
          ShellDestination(
            label: 'Thực đơn',
            icon: Icons.restaurant_menu_outlined,
            selectedIcon: Icons.restaurant_menu_rounded,
          ),
          ShellDestination(
            label: 'Kho bếp',
            icon: Icons.verified_user_outlined,
            selectedIcon: Icons.verified_user_rounded,
          ),
          ShellDestination(
            label: 'Nhiệm vụ',
            icon: Icons.assignment_turned_in_outlined,
            selectedIcon: Icons.assignment_turned_in_rounded,
          ),
          ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
        ],
      );
    },
    branches: [
      _branch(AppPaths.chefHome, const TenantModuleGate(module: TenantModules.nutrition, child: ChefHomePage())),
      _branch(AppPaths.chefMenus, const TenantModuleGate(module: TenantModules.nutrition, child: ChefMenusPage())),
      _branch(
        AppPaths.chefInventory,
        const TenantModuleGate(
          anyOf: [TenantModules.nutrition, TenantModules.procurement],
          child: ChefInventorySafetyPage(),
        ),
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
