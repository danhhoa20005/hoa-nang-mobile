import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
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
abstract final class FacebookQuickRailCatalog {
  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role) {
    FacebookMenuShortcut goTab(String t, String g, IconData i, Color col, String path) =>
        FacebookMenuShortcut(title: t, group: g, icon: i, accentColor: col, onTap: () => c.go(path));
    FacebookMenuShortcut push(String t, String g, IconData i, Color col, String path) =>
        FacebookMenuShortcut(title: t, group: g, icon: i, accentColor: col, onTap: () => c.push(path));
    bool has(String m) => isTenantModuleEnabled(c, m);
    bool hasAny(List<String> ms) => isAnyTenantModuleEnabled(c, ms);

    return switch (role) {
      UserRole.parent => [
        if (has(TenantModules.dailyCare))
          goTab('Sổ bé', 'Hằng ngày', Icons.menu_book_rounded, AppPalette.macawBlue, AppPaths.parentCare),
        if (has(TenantModules.pickups))
          goTab('Đón trẻ', 'Hằng ngày', Icons.directions_walk_rounded, AppPalette.orange, AppPaths.parentPickup),
        if (has(TenantModules.attendance))
          push('Điểm danh', 'Chuyên cần', Icons.fact_check_rounded, AppPalette.brandGreen, AttendancePaths.parent),
        if (has(TenantModules.nutrition))
          push('Thực đơn', 'Dinh dưỡng', Icons.restaurant_menu_rounded, AppPalette.beeDepth, '/parent/menu'),
      ],
      UserRole.teacher => [
        if (has(TenantModules.students))
          goTab('Học sinh', 'Lớp tôi', Icons.groups_rounded, AppPalette.macawBlue, AppPaths.teacherClass),
        if (has(TenantModules.attendance))
          push('Điểm danh', 'Lớp học', Icons.fact_check_rounded, AppPalette.brandGreen, AttendancePaths.teacher),
        if (has(TenantModules.dailyCare))
          goTab('Sổ chăm sóc', 'Lớp học', Icons.favorite_rounded, AppPalette.cardinalRed, AppPaths.teacherCare),
        if (has(TenantModules.nutrition))
          push('Thực đơn', 'Dị ứng lớp', Icons.restaurant_rounded, AppPalette.orange, '/teacher/menu'),
      ],
      UserRole.principal => [
        goTab('Tổng quan', 'Điều hành', Icons.dashboard_rounded, AppPalette.brandGreen, AppPaths.principalHome),
        if (hasAny(const [
          TenantModules.attendance,
          TenantModules.hr,
          TenantModules.nutrition,
          TenantModules.finance,
          TenantModules.procurement,
          TenantModules.timekeeping,
          TenantModules.pickups,
        ]))
          goTab('Phê duyệt', 'Xử lý nhanh', Icons.fact_check_rounded, AppPalette.orange, AppPaths.principalApprovals),
        if (hasAny(const [
          TenantModules.attendance,
          TenantModules.students,
          TenantModules.classrooms,
          TenantModules.nutrition,
          TenantModules.guard,
          TenantModules.pickups,
        ]))
          goTab('Điều hành', 'Trường học', Icons.domain_rounded, AppPalette.macawBlue, AppPaths.principalOperations),
        if (hasAny(const [TenantModules.reports, TenantModules.finance]))
          goTab('Báo cáo', 'Thống kê', Icons.assessment_rounded, AppPalette.purple, AppPaths.principalReports),
      ],
      UserRole.accountant => [
        if (has(TenantModules.finance)) ...[
          goTab('Tổng quan', 'Kế toán', Icons.dashboard_rounded, AppPalette.brandGreen, AppPaths.accountantHome),
          goTab('Học phí', 'Thu học phí', Icons.receipt_long_rounded, AppPalette.macawBlue, AppPaths.accountantTuition),
        ],
        if (hasAny(const [TenantModules.finance, TenantModules.hr]))
          goTab('Chi & Lương', 'Chi phí', Icons.payments_rounded, AppPalette.orange, AppPaths.accountantExpenses),
        if (has(TenantModules.finance))
          goTab(
            'Sổ quỹ',
            'Đối soát',
            Icons.account_balance_wallet_rounded,
            AppPalette.purple,
            AppPaths.accountantCashbook,
          ),
      ],
      UserRole.chef => [
        if (has(TenantModules.nutrition)) ...[
          goTab('Bếp hôm nay', 'Suất ăn', Icons.soup_kitchen_rounded, AppPalette.orange, AppPaths.chefHome),
          goTab('Thực đơn', 'Dinh dưỡng', Icons.restaurant_menu_rounded, AppPalette.brandGreen, AppPaths.chefMenus),
        ],
        if (hasAny(const [TenantModules.nutrition, TenantModules.procurement]))
          goTab('Kho & ATTP', 'Lưu mẫu', Icons.verified_user_rounded, AppPalette.macawBlue, AppPaths.chefInventory),
        if (has(TenantModules.reports))
          goTab('Nhiệm vụ', 'Công việc', Icons.assignment_turned_in_rounded, AppPalette.purple, AppPaths.chefTasks),
      ],
      UserRole.hr => [
        if (has(TenantModules.hr))
          goTab('Nhân sự', 'Hồ sơ', Icons.badge_rounded, AppPalette.brandGreen, AppPaths.hrHome),
        if (hasAny(const [TenantModules.hr, TenantModules.classrooms]))
          goTab('Phân công', 'Lớp & Ca', Icons.groups_rounded, AppPalette.macawBlue, AppPaths.hrStaffing),
        if (hasAny(const [TenantModules.hr, TenantModules.timekeeping]))
          goTab('Chấm công', 'Toàn trường', Icons.fingerprint_rounded, AppPalette.orange, AppPaths.hrAttendance),
        if (has(TenantModules.hr))
          goTab('Lương & Tin', 'Nội bộ', Icons.payments_rounded, AppPalette.purple, AppPaths.hrPayroll),
      ],
      UserRole.guard => [
        if (has(TenantModules.guard))
          goTab('Trực cổng', 'Tổng quan', Icons.security_rounded, AppPalette.brandGreen, AppPaths.guardHome),
        if (hasAny(const [TenantModules.guard, TenantModules.pickups]))
          goTab('Đón trả', 'Xác thực', Icons.how_to_reg_rounded, AppPalette.macawBlue, AppPaths.guardGate),
        if (has(TenantModules.guard)) ...[
          goTab('Khách & Hàng', 'Sổ cổng', Icons.local_shipping_rounded, AppPalette.orange, AppPaths.guardLogs),
          goTab('Sự cố & Ca', 'An ninh', Icons.report_problem_rounded, AppPalette.cardinalRed, AppPaths.guardSafety),
        ],
      ],
      UserRole.unsupported => const [],
    };
  }
}
