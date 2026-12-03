import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/accounting_ops/presentation/pages/accountant_cashbook_page.dart';
import '../../features/accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart';
import '../../features/accounting_ops/presentation/pages/accountant_home_page.dart';
import '../../features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Kế toán 5 tab: Tổng quan / Học phí / Chi phí / Sổ quỹ / Menu.
StatefulShellRoute accountantShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      return RoleShellScaffold(
        shell: shell,
        destinations: const [
          ShellDestination(label: 'Tổng quan', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded),
          ShellDestination(
            label: 'Học phí',
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long_rounded,
          ),
          ShellDestination(label: 'Chi phí', icon: Icons.payments_outlined, selectedIcon: Icons.payments_rounded),
          ShellDestination(
            label: 'Sổ quỹ',
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet_rounded,
          ),
          ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
        ],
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
          anyOf: [TenantModules.finance, TenantModules.hr],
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
