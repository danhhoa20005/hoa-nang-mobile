import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/navigation/role_nav_registry.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Một lối tắt chuẩn Facebook Menu (dùng cho cả hàng ngang "Lối tắt của bạn" và lưới thẻ 2 cột).
class FacebookMenuShortcut {
  const FacebookMenuShortcut({
    required this.title,
    required this.group,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.imageAsset,
    this.keywords = '',
  });

  final String title;
  final String group;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;
  final String? imageAsset;
  final String keywords;

  /// Kiểm tra khớp từ khóa tìm kiếm trực tiếp trên thanh tìm kiếm Menu.
  bool matchesQuery(String normalizedQuery) {
    if (normalizedQuery.isEmpty) return true;
    return '$title $group $keywords'.toLowerCase().contains(normalizedQuery);
  }
}

/// Dải lối tắt 1 chạm hàng ngang "Lối tắt của bạn" chuẩn Facebook Menu cho toàn bộ 7 vai trò.
///
/// Đồng bộ tuyệt đối cổng phân hệ với [RoleNavRegistry] và ẩn hoàn toàn các lối tắt an ninh cổng
/// đối với nhân viên hỗ trợ (`isNonSecuritySupportStaff`).
abstract final class FacebookQuickRailCatalog {
  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role, {AuthUser? user}) {
    final l = c.l10n;
    FacebookMenuShortcut goTab(String t, String g, IconData i, Color col, String path) =>
        FacebookMenuShortcut(title: t, group: g, icon: i, accentColor: col, onTap: () => c.go(path));
    FacebookMenuShortcut push(String t, String g, IconData i, Color col, String path) =>
        FacebookMenuShortcut(title: t, group: g, icon: i, accentColor: col, onTap: () => c.push(path));
    bool has(String m) => isTenantModuleEnabled(c, m);
    bool hasAny(List<String> ms) => isAnyTenantModuleEnabled(c, ms);

    return switch (role) {
      UserRole.parent => [
        if (has(TenantModules.attendance))
          push(
            l.parentHomeQuickAttendance,
            l.menuGroupAttendance,
            Icons.fact_check_rounded,
            AppPalette.brandGreen,
            AttendancePaths.parent,
          ),
        if (has(TenantModules.nutrition))
          push(l.navMenus, l.menuGroupNutrition, Icons.restaurant_menu_rounded, AppPalette.beeDepth, '/parent/menu'),
        if (has(TenantModules.finance))
          push(
            l.settingsTuition,
            l.menuGroupFinance,
            Icons.receipt_long_rounded,
            AppPalette.macawBlue,
            TuitionPaths.parentList,
          ),
        if (has(TenantModules.attendance))
          push(
            l.leaveRequestsTitle,
            l.menuGroupAttendance,
            Icons.event_busy_rounded,
            AppPalette.orange,
            LeaveRequestsPaths.parentList,
          ),
        if (has(TenantModules.students))
          push(
            l.settingsChildHealth,
            l.menuGroupHealthTracking,
            Icons.health_and_safety_rounded,
            AppPalette.cardinalRed,
            '/parent/health',
          ),
      ],
      UserRole.teacher => [
        if (has(TenantModules.students))
          goTab(
            l.menuShortcutStudents,
            l.menuGroupMyClass,
            Icons.groups_rounded,
            AppPalette.macawBlue,
            AppPaths.teacherClass,
          ),
        if (has(TenantModules.attendance))
          push(
            l.teacherHomeQuickAttendance,
            l.menuGroupClassroom,
            Icons.fact_check_rounded,
            AppPalette.brandGreen,
            AttendancePaths.teacher,
          ),
        if (has(TenantModules.dailyCare))
          goTab(
            l.teacherHomeQuickCare,
            l.menuGroupClassroom,
            Icons.favorite_rounded,
            AppPalette.cardinalRed,
            AppPaths.teacherCare,
          ),
        if (has(TenantModules.nutrition))
          push(l.navMenus, l.menuGroupClassAllergies, Icons.restaurant_rounded, AppPalette.orange, '/teacher/menu'),
      ],
      UserRole.principal => [
        goTab(
          l.navOverview,
          l.menuGroupOperations,
          Icons.dashboard_rounded,
          AppPalette.brandGreen,
          AppPaths.principalHome,
        ),
        if (hasAny(RoleNavRegistry.principalApprovalsModules))
          goTab(
            l.navApprovals,
            l.menuGroupQuickAction,
            Icons.fact_check_rounded,
            AppPalette.orange,
            AppPaths.principalApprovals,
          ),
        if (hasAny(RoleNavRegistry.principalOperationsModules))
          goTab(
            l.navOperations,
            l.menuGroupSchool,
            Icons.domain_rounded,
            AppPalette.macawBlue,
            AppPaths.principalOperations,
          ),
        if (hasAny(RoleNavRegistry.principalReportsModules))
          goTab(
            l.navReports,
            l.menuGroupAnalytics,
            Icons.assessment_rounded,
            AppPalette.purple,
            AppPaths.principalReports,
          ),
      ],
      UserRole.accountant => [
        if (has(TenantModules.finance)) ...[
          goTab(
            l.navOverview,
            l.menuGroupAccounting,
            Icons.dashboard_rounded,
            AppPalette.brandGreen,
            AppPaths.accountantHome,
          ),
          goTab(
            l.navTuition,
            l.menuGroupTuition,
            Icons.receipt_long_rounded,
            AppPalette.macawBlue,
            AppPaths.accountantTuition,
          ),
        ],
        if (hasAny(RoleNavRegistry.accountantExpensesModules))
          goTab(
            l.menuShortcutExpensesPayroll,
            l.menuGroupExpenses,
            Icons.payments_rounded,
            AppPalette.orange,
            AppPaths.accountantExpenses,
          ),
        if (has(TenantModules.finance))
          goTab(
            l.navCashbook,
            l.menuGroupReconciliation,
            Icons.account_balance_wallet_rounded,
            AppPalette.purple,
            AppPaths.accountantCashbook,
          ),
      ],
      UserRole.chef => [
        if (has(TenantModules.nutrition)) ...[
          goTab(
            l.menuShortcutKitchenToday,
            l.menuGroupServings,
            Icons.soup_kitchen_rounded,
            AppPalette.orange,
            AppPaths.chefHome,
          ),
          goTab(
            l.navMenus,
            l.menuGroupNutrition,
            Icons.restaurant_menu_rounded,
            AppPalette.brandGreen,
            AppPaths.chefMenus,
          ),
        ],
        if (hasAny(RoleNavRegistry.chefInventoryModules))
          goTab(
            l.menuShortcutKitchenSafety,
            l.menuGroupFoodSamples,
            Icons.verified_user_rounded,
            AppPalette.macawBlue,
            AppPaths.chefInventory,
          ),
        if (has(TenantModules.reports))
          goTab(
            l.navTasks,
            l.menuGroupTasks,
            Icons.assignment_turned_in_rounded,
            AppPalette.purple,
            AppPaths.chefTasks,
          ),
      ],
      UserRole.hr => [
        if (hasAny(RoleNavRegistry.hrHomeModules))
          goTab(l.navHr, l.menuGroupRecords, Icons.badge_rounded, AppPalette.brandGreen, AppPaths.hrHome),
        if (hasAny(RoleNavRegistry.hrStaffingModules))
          goTab(l.navStaffing, l.menuGroupClassShifts, Icons.groups_rounded, AppPalette.macawBlue, AppPaths.hrStaffing),
        if (hasAny(RoleNavRegistry.hrAttendanceModules))
          goTab(
            l.navTimekeeping,
            l.menuGroupSchoolWide,
            Icons.fingerprint_rounded,
            AppPalette.orange,
            AppPaths.hrAttendance,
          ),
        if (hasAny(RoleNavRegistry.hrPayrollModules))
          goTab(
            l.menuShortcutPayrollNotices,
            l.menuGroupInternal,
            Icons.payments_rounded,
            AppPalette.purple,
            AppPaths.hrPayroll,
          ),
      ],
      UserRole.guard when user?.isNonSecuritySupportStaff ?? false => [
        goTab(l.navWorkspace, l.menuGroupOverview, Icons.home_work_rounded, AppPalette.brandGreen, AppPaths.guardHome),
        if (has(TenantModules.timekeeping))
          push(
            l.settingsTimekeeping,
            l.menuGroupTimekeeping,
            Icons.fingerprint_rounded,
            AppPalette.macawBlue,
            StaffTimekeepingPaths.timekeepingFor(role),
          ),
        if (has(TenantModules.hr))
          push(
            l.settingsSchedule,
            l.menuGroupSchedule,
            Icons.calendar_month_rounded,
            AppPalette.orange,
            StaffTimekeepingPaths.scheduleFor(role),
          ),
        if (has(TenantModules.notifications))
          push(
            l.settingsNotifications,
            l.menuGroupInbox,
            Icons.notifications_rounded,
            AppPalette.purple,
            NotificationsPaths.forRole(role),
          ),
      ],
      UserRole.guard => [
        if (has(TenantModules.guard))
          goTab(l.navGateDuty, l.menuGroupOverview, Icons.security_rounded, AppPalette.brandGreen, AppPaths.guardHome),
        if (hasAny(RoleNavRegistry.guardGateModules))
          goTab(
            l.navGatePickup,
            l.menuGroupVerification,
            Icons.how_to_reg_rounded,
            AppPalette.macawBlue,
            AppPaths.guardGate,
          ),
        if (has(TenantModules.guard)) ...[
          goTab(
            l.menuShortcutVisitorsGoods,
            l.menuGroupGateLog,
            Icons.local_shipping_rounded,
            AppPalette.orange,
            AppPaths.guardLogs,
          ),
          goTab(
            l.menuShortcutIncidentsShifts,
            l.menuGroupSecurity,
            Icons.report_problem_rounded,
            AppPalette.cardinalRed,
            AppPaths.guardSafety,
          ),
        ],
      ],
      UserRole.unsupported => const [],
    };
  }
}
