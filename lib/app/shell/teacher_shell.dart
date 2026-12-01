import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/chat/presentation/pages/conversations_page.dart';
import '../../features/classrooms/presentation/pages/class_students_page.dart';
import '../../features/daily_care/presentation/pages/teacher_care_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../../features/teacher_home/presentation/pages/teacher_home_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell giáo viên: Hôm nay / Lớp học / Chăm sóc / Tin nhắn / Cá nhân.
StatefulShellRoute teacherShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final l10n = context.l10n;
      return RoleShellScaffold(
        shell: shell,
        destinations: [
          ShellDestination(label: l10n.navToday, icon: Icons.today_outlined, selectedIcon: Icons.today_rounded),
          ShellDestination(label: l10n.navClass, icon: Icons.groups_outlined, selectedIcon: Icons.groups_rounded),
          ShellDestination(
            label: l10n.navCare,
            icon: Icons.favorite_border_rounded,
            selectedIcon: Icons.favorite_rounded,
          ),
          ShellDestination(
            label: l10n.navMessages,
            icon: Icons.chat_bubble_outline_rounded,
            selectedIcon: Icons.chat_bubble_rounded,
          ),
          ShellDestination(
            label: l10n.navPersonal,
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
          ),
        ],
      );
    },
    branches: [
      _branch(AppPaths.teacherHome, const TeacherHomePage()),
      _branch(
        AppPaths.teacherClass,
        const TenantModuleGate(module: TenantModules.students, child: ClassStudentsPage()),
      ),
      _branch(AppPaths.teacherCare, const TenantModuleGate(module: TenantModules.dailyCare, child: TeacherCarePage())),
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
