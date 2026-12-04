import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/accounting_ops/presentation/pages/accountant_cashbook_page.dart';
import '../../features/accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart';
import '../../features/accounting_ops/presentation/pages/accountant_home_page.dart';
import '../../features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Kế toán 5 tab: Tổng quan / Học phí / Chi phí / Sổ quỹ / Menu.
StatefulShellRoute accountantShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final visible = RoleNavRegistry.visibleDestinations(
        role: UserRole.accountant,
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
      _branch(
        AppPaths.accountantHome,
        const TenantModuleGate(module: TenantModules.finance, child: AccountantHomePage()),
      ),
      _branch(
        AppPaths.accountantTuition,
        const TenantModuleGate(module: TenantModules.finance, child: AccountantTuitionPage()),
      ),
      _branch(
        AppPaths.accountantExpenses,
        const TenantModuleGate(
          anyOf: RoleNavRegistry.accountantExpensesModules,
          child: AccountantExpensesPayrollPage(),
        ),
      ),
      _branch(
        AppPaths.accountantCashbook,
        const TenantModuleGate(module: TenantModules.finance, child: AccountantCashbookPage()),
      ),
      _branch(AppPaths.accountantAccount, const AccountPage()),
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
