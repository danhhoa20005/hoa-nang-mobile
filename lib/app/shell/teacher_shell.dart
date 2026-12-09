import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/chat/presentation/pages/conversations_page.dart';
import '../../features/classrooms/presentation/pages/class_students_page.dart';
import '../../features/daily_care/presentation/pages/teacher_care_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../../features/teacher_home/presentation/pages/teacher_home_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'session_scope.dart';
import 'tenant_module_gate.dart';

/// Shell giáo viên: Hôm nay / Lớp học / Chăm sóc / Tin nhắn / Menu.
StatefulShellRoute teacherShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final chatUnread = watchChatUnreadCount(context);
      final visible = RoleNavRegistry.visibleDestinations(
        role: UserRole.teacher,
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
      _branch(AppPaths.teacherHome, const TeacherHomePage()),
      _branch(
        AppPaths.teacherClass,
        const TenantModuleGate(module: TenantModules.students, child: ClassStudentsPage()),
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppPaths.teacherCare,
            pageBuilder: (_, state) => NoTransitionPage(
              key: state.pageKey,
              child: TenantModuleGate(
                module: TenantModules.dailyCare,
                child: TeacherCarePage(
                  initialStudentId: state.uri.queryParameters['studentId'],
                  initialDateKey: state.uri.queryParameters['date'],
                ),
              ),
            ),
          ),
        ],
      ),
      _branch(AppPaths.teacherMessages, const TenantModuleGate(module: TenantModules.chat, child: ConversationsPage())),
      _branch(AppPaths.teacherAccount, const AccountPage()),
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
