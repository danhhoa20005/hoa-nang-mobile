import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/chat/presentation/pages/conversations_page.dart';
import '../../features/daily_care/presentation/pages/parent_care_book_page.dart';
import '../../features/parent_home/presentation/pages/parent_home_page.dart';
import '../../features/pickups/presentation/pages/parent_pickup_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'session_scope.dart';
import 'tenant_module_gate.dart';

/// Shell phụ huynh: Trang chủ / Sổ bé / Đón trẻ / Tin nhắn / Menu.
StatefulShellRoute parentShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final chatUnread = watchChatUnreadCount(context);
      final visible = RoleNavRegistry.visibleDestinations(
        role: UserRole.parent,
        user: session?.user,
        tenant: session?.tenant,
        chatEnabled: isBuildChatEnabled(),
      );
      return RoleShellScaffold(
        shell: shell,
        destinations: RoleNavRegistry.shellDestinations(context.l10n, visible, chatUnreadCount: chatUnread),
        visibleBranchIndices: [for (final d in visible) d.branchIndex],
      );
    },
    branches: [
      _branch(AppPaths.parentHome, const ParentHomePage()),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppPaths.parentCare,
            pageBuilder: (_, state) => NoTransitionPage(
              key: state.pageKey,
              child: TenantModuleGate(
                module: TenantModules.dailyCare,
                child: ParentCareBookPage(initialDateKey: state.uri.queryParameters['date']),
              ),
            ),
          ),
        ],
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
