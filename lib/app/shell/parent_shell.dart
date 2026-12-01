import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/chat/presentation/pages/conversations_page.dart';
import '../../features/daily_care/presentation/pages/parent_care_book_page.dart';
import '../../features/parent_home/presentation/pages/parent_home_page.dart';
import '../../features/pickups/presentation/pages/parent_pickup_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell phụ huynh: Trang chủ / Sổ bé / Đón trẻ / Tin nhắn / Tài khoản.
StatefulShellRoute parentShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final l10n = context.l10n;
      return RoleShellScaffold(
        shell: shell,
        destinations: [
          ShellDestination(label: l10n.navHome, icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
          ShellDestination(
            label: l10n.navCareBook,
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book_rounded,
          ),
          ShellDestination(
            label: l10n.navPickup,
            icon: Icons.directions_walk_outlined,
            selectedIcon: Icons.directions_walk_rounded,
          ),
          ShellDestination(
            label: l10n.navMessages,
            icon: Icons.chat_bubble_outline_rounded,
            selectedIcon: Icons.chat_bubble_rounded,
          ),
          ShellDestination(
            label: l10n.navAccount,
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
          ),
        ],
      );
    },
    branches: [
      _branch(AppPaths.parentHome, const ParentHomePage()),
      _branch(
        AppPaths.parentCare,
        const TenantModuleGate(module: TenantModules.dailyCare, child: ParentCareBookPage()),
      ),
      _branch(AppPaths.parentPickup, const TenantModuleGate(module: TenantModules.pickups, child: ParentPickupPage())),
      _branch(AppPaths.parentMessages, const TenantModuleGate(module: TenantModules.chat, child: ConversationsPage())),
      _branch(AppPaths.parentAccount, const AccountPage()),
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
