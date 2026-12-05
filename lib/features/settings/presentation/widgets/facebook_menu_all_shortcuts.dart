import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import 'facebook_menu_cards.dart';
import 'facebook_menu_catalog.dart';

typedef _K = HoaNangKitAssets;
typedef _TK = StaffTimekeepingPaths;
typedef _PR = StaffPayrollPaths;

/// Một nhóm lối tắt có tiêu đề phân tách rõ trên Menu (dùng cho 3 nhóm công việc của Giáo viên).
class FacebookShortcutSection {
  const FacebookShortcutSection({required this.title, required this.items});

  final String title;
  final List<FacebookMenuShortcut> items;
}

/// Danh mục thẻ 2 cột "Tất cả lối tắt" chuẩn Facebook Menu cho Phụ huynh và 6 vai trò Nhân sự.
abstract final class FacebookAllShortcutsCatalog {
  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role) => switch (role) {
    UserRole.unsupported => const [],
    UserRole.parent => _parent(c),
    _ => _staff(c, role),
  };

  /// Trả danh sách 3 nhóm lối tắt có tiêu đề rõ ràng dành riêng cho Giáo viên:
  /// 1. Công việc lớp học (`rdMenuTeacherGroupClass`)
  /// 2. Chăm sóc & bữa ăn (`rdMenuTeacherGroupCare`)
  /// 3. Công việc & hồ sơ cá nhân (`rdMenuTeacherGroupPersonal`)
  static List<FacebookShortcutSection> teacherSections(BuildContext c) {
    final l = c.l10n;
    const role = UserRole.teacher;
    bool has(String m) => isTenantModuleEnabled(c, m);
    FacebookMenuShortcut item(String t, String g, IconData i, String img, Color col, VoidCallback onTap, String kw) =>
        FacebookMenuShortcut(
          title: t,
          group: g,
          icon: i,
          imageAsset: img,
          accentColor: col,
          keywords: kw,
          onTap: onTap,
        );

    final classItems = <FacebookMenuShortcut>[
      if (has(TenantModules.students))
        item(
          l.menuShortcutStudents,
          l.rdMenuTeacherGroupClass,
          Icons.groups_rounded,
          _K.moduleSchool,
          AppPalette.macawBlue,
          () => c.go(AppPaths.teacherClass),
          'lop hoc hoc sinh danh sach lop class students',
        ),
      if (has(TenantModules.attendance))
        item(
          l.menuShortcutClassAttendance,
          l.rdMenuTeacherGroupClass,
          Icons.fact_check_rounded,
          _K.moduleAttendance,
          AppPalette.brandGreen,
          () => c.push(AttendancePaths.teacher),
          'diem danh si so class attendance',
        ),
      if (has(TenantModules.attendance))
        item(
          l.menuShortcutStudentLeaves,
          l.rdMenuTeacherGroupClass,
          Icons.mail_outline_rounded,
          _K.moduleMessages,
          AppPalette.purple,
          () => c.push(LeaveRequestsPaths.teacherList),
          'don xin nghi student leave',
        ),
      if (has(TenantModules.pickups))
        item(
          l.menuShortcutStudentPickups,
          l.rdMenuTeacherGroupClass,
          Icons.how_to_reg_rounded,
          _K.moduleSchool,
          AppPalette.orange,
          () => c.push('/teacher/pickups'),
          'don tra tre otp pickup',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        item(
          l.settingsClassAnnouncements,
          l.rdMenuTeacherGroupClass,
          Icons.campaign_rounded,
          _K.moduleSchool,
          AppPalette.orange,
          () => c.push(AnnouncementsPaths.forRole(role)),
          'thong bao lop announcements',
        ),
    ];

    final careItems = <FacebookMenuShortcut>[
      if (has(TenantModules.dailyCare)) ...[
        item(
          l.dailyCareTeacherTitle,
          l.rdMenuTeacherGroupCare,
          Icons.favorite_rounded,
          _K.moduleHealth,
          AppPalette.cardinalRed,
          () => c.go(AppPaths.teacherCare),
          'so cham soc daily care',
        ),
        item(
          l.rdMenuShortcutCareHistory,
          l.rdMenuShortcutCareHistorySub,
          Icons.history_rounded,
          _K.stickerBook,
          AppPalette.actionStrong,
          () => c.push('/teacher/care/history'),
          'lich su cham soc xem lai so lop care history',
        ),
      ],
      if (has(TenantModules.nutrition))
        item(
          l.menuShortcutClassMenuAllergies,
          l.rdMenuTeacherGroupCare,
          Icons.restaurant_menu_rounded,
          _K.moduleMeal,
          AppPalette.beeDepth,
          () => c.push('/teacher/menu'),
          'thuc don di ung menu allergy',
        ),
    ];

    final personalItems = <FacebookMenuShortcut>[
      if (has(TenantModules.timekeeping))
        item(
          l.settingsTimekeeping,
          l.rdMenuTeacherGroupPersonal,
          Icons.fingerprint_rounded,
          _K.moduleGrowth,
          AppPalette.brandGreen,
          () => c.push(_TK.timekeepingFor(role)),
          'cham cong bu cong timekeeping',
        ),
      if (has(TenantModules.hr))
        item(
          l.settingsSchedule,
          l.rdMenuTeacherGroupPersonal,
          Icons.calendar_month_rounded,
          _K.moduleCalendar,
          AppPalette.macawBlue,
          () => c.push(_TK.scheduleFor(role)),
          'lich lam viec phan cong schedule',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        item(
          l.settingsTimesheets,
          l.rdMenuTeacherGroupPersonal,
          Icons.fact_check_rounded,
          _K.moduleAttendance,
          AppPalette.actionStrong,
          () => c.push(_TK.timesheetsFor(role)),
          'bang cong timesheet',
        ),
      if (has(TenantModules.hr)) ...[
        item(
          l.settingsPayroll,
          l.rdMenuTeacherGroupPersonal,
          Icons.payments_rounded,
          _K.moduleFees,
          AppPalette.beeDepth,
          () => c.push(_PR.payrollFor(role)),
          'phieu luong payroll',
        ),
        item(
          l.settingsStaffLeave,
          l.rdMenuTeacherGroupPersonal,
          Icons.event_busy_rounded,
          _K.moduleCalendar,
          AppPalette.cardinalRed,
          () => c.push(_PR.staffLeaveFor(role)),
          'don nghi ca nhan staff leave',
        ),
      ],
      if (has(TenantModules.reports))
        item(
          l.menuShortcutPrincipalTasks,
          l.rdMenuTeacherGroupPersonal,
          Icons.assignment_turned_in_rounded,
          _K.moduleLearning,
          AppPalette.macawBlue,
          () => c.push(StaffTasksPaths.forRole(role)),
          'nhiem vu giao viec tasks',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        item(
          l.settingsInternalNotices,
          l.rdMenuTeacherGroupPersonal,
          Icons.announcement_rounded,
          _K.moduleSchool,
          AppPalette.purple,
          () => c.push(_TK.internalNoticesFor(role)),
          'thong bao noi bo internal notices',
        ),
      if (has(TenantModules.notifications))
        item(
          l.settingsNotifications,
          l.rdMenuTeacherGroupPersonal,
          Icons.notifications_rounded,
          _K.moduleNotifications,
          AppPalette.featherGreen,
          () => c.push(NotificationsPaths.forRole(role)),
          'thong bao notifications',
        ),
      item(
        l.settingsPersonalProfile,
        l.rdMenuTeacherGroupPersonal,
        Icons.badge_outlined,
        _K.moduleProfile,
        AppPalette.macawBlue,
        () => c.push(AppPaths.personalProfile),
        'ho so ca nhan personal profile',
      ),
    ];

    return [
      if (classItems.isNotEmpty) FacebookShortcutSection(title: l.rdMenuTeacherGroupClass, items: classItems),
      if (careItems.isNotEmpty) FacebookShortcutSection(title: l.rdMenuTeacherGroupCare, items: careItems),
      if (personalItems.isNotEmpty) FacebookShortcutSection(title: l.rdMenuTeacherGroupPersonal, items: personalItems),
    ];
  }

  static List<FacebookMenuShortcut> _parent(BuildContext c) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);
    FacebookMenuShortcut item(String t, String g, IconData i, String img, Color col, String path, String kw) =>
        FacebookMenuShortcut(
          title: t,
          group: g,
          icon: i,
          imageAsset: img,
          accentColor: col,
          keywords: kw,
          onTap: () => c.push(path),
        );

    return [
      if (has(TenantModules.students)) ...[
        item(
          l.settingsChildProfile,
          l.menuGroupChildRecord,
          Icons.child_care_rounded,
          _K.moduleProfile,
          AppPalette.macawBlue,
          '/parent/profile',
          'be hoc sinh thong tin child profile',
        ),
        item(
          l.settingsChildHealth,
          l.menuGroupHealthTracking,
          Icons.health_and_safety_rounded,
          _K.moduleHealth,
          AppPalette.cardinalRed,
          '/parent/health',
          'suc khoe di ung health allergy',
        ),
      ],
      if (has(TenantModules.attendance))
        item(
          l.leaveRequestsTitle,
          l.menuGroupAttendance,
          Icons.event_busy_rounded,
          _K.moduleCalendar,
          AppPalette.orange,
          LeaveRequestsPaths.parentList,
          'xin nghi phep leave request',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.profileRequestsAnyOf))
        item(
          l.settingsProfileRequests,
          l.menuGroupAdmin,
          Icons.edit_note_rounded,
          _K.stickerBook,
          AppPalette.purple,
          ProfileRequestsPaths.list,
          'cap nhat ho so profile update',
        ),
      if (has(TenantModules.feedback))
        item(
          l.settingsFeedback,
          l.menuGroupSchoolContact,
          Icons.rate_review_rounded,
          _K.moduleMessages,
          AppPalette.actionStrong,
          FeedbackPaths.parentList,
          'gop y phan hoi feedback',
        ),
      if (has(TenantModules.finance))
        item(
          l.settingsTuition,
          l.menuGroupFinance,
          Icons.receipt_long_rounded,
          _K.moduleFees,
          AppPalette.brandGreen,
          TuitionPaths.parentList,
          'hoc phi hoa don tuition invoice',
        ),
      if (has(TenantModules.notifications))
        item(
          l.settingsNotifications,
          l.menuGroupUpdates,
          Icons.notifications_rounded,
          _K.moduleNotifications,
          AppPalette.orange,
          NotificationsPaths.parent,
          'thong bao notifications',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        item(
          l.settingsClassAnnouncements,
          l.menuGroupClassNews,
          Icons.campaign_rounded,
          _K.moduleSchool,
          AppPalette.macawBlue,
          AnnouncementsPaths.parentList,
          'thong bao lop announcements',
        ),
      if (has(TenantModules.attendance))
        item(
          l.menuShortcutMonthlyAttendance,
          l.menuGroupAttendance,
          Icons.fact_check_rounded,
          _K.moduleAttendance,
          AppPalette.featherGreen,
          AttendancePaths.parent,
          'diem danh attendance',
        ),
      if (has(TenantModules.nutrition))
        item(
          l.menuShortcutMenuNutrition,
          l.menuGroupBoarding,
          Icons.restaurant_menu_rounded,
          _K.moduleMeal,
          AppPalette.beeDepth,
          '/parent/menu',
          'thuc don bua an menu nutrition',
        ),
    ];
  }

  static List<FacebookMenuShortcut> _staff(BuildContext c, UserRole role) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);
    FacebookMenuShortcut item(String t, String g, IconData i, String img, Color col, VoidCallback onTap, String kw) =>
        FacebookMenuShortcut(
          title: t,
          group: g,
          icon: i,
          imageAsset: img,
          accentColor: col,
          keywords: kw,
          onTap: onTap,
        );

    return [
      if (has(TenantModules.timekeeping))
        item(
          l.settingsTimekeeping,
          l.menuGroupTimekeeping,
          Icons.fingerprint_rounded,
          _K.moduleGrowth,
          AppPalette.brandGreen,
          () => c.push(_TK.timekeepingFor(role)),
          'cham cong bu cong timekeeping',
        ),
      if (has(TenantModules.hr))
        item(
          l.settingsSchedule,
          l.menuGroupSchedule,
          Icons.calendar_month_rounded,
          _K.moduleCalendar,
          AppPalette.macawBlue,
          () => c.push(_TK.scheduleFor(role)),
          'lich lam viec phan cong schedule',
        ),
      // APP-02: Bảng công xác nhận & Tin nội bộ dùng cùng quyền `/hr/internal/*` (`hrInternalAnyOf`).
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        item(
          l.settingsTimesheets,
          l.menuGroupTimesheets,
          Icons.fact_check_rounded,
          _K.moduleAttendance,
          AppPalette.actionStrong,
          () => c.push(_TK.timesheetsFor(role)),
          'bang cong timesheet',
        ),
      if (has(TenantModules.hr)) ...[
        item(
          l.settingsPayroll,
          l.menuGroupMyPayroll,
          Icons.payments_rounded,
          _K.moduleFees,
          AppPalette.beeDepth,
          () => c.push(_PR.payrollFor(role)),
          'phieu luong payroll',
        ),
        item(
          l.settingsStaffLeave,
          l.menuGroupPersonalLeave,
          Icons.event_busy_rounded,
          _K.moduleCalendar,
          AppPalette.cardinalRed,
          () => c.push(_PR.staffLeaveFor(role)),
          'don nghi ca nhan staff leave',
        ),
      ],
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        item(
          l.settingsInternalNotices,
          l.menuGroupSchoolNews,
          Icons.announcement_rounded,
          _K.moduleSchool,
          AppPalette.purple,
          () => c.push(_TK.internalNoticesFor(role)),
          'thong bao noi bo internal notices',
        ),
      if (has(TenantModules.reports))
        item(
          role == UserRole.principal ? l.menuShortcutAssignDeptTasks : l.menuShortcutPrincipalTasks,
          l.menuGroupInternalWork,
          Icons.assignment_turned_in_rounded,
          _K.moduleLearning,
          AppPalette.macawBlue,
          () => role == UserRole.chef ? c.go(AppPaths.chefTasks) : c.push(StaffTasksPaths.forRole(role)),
          'nhiem vu giao viec tasks',
        ),
      if ((role == UserRole.teacher || role == UserRole.principal) &&
          isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        item(
          l.settingsClassAnnouncements,
          l.menuGroupClassComms,
          Icons.campaign_rounded,
          _K.moduleSchool,
          AppPalette.orange,
          () => c.push(AnnouncementsPaths.forRole(role)),
          'thong bao lop announcements',
        ),
      if (has(TenantModules.notifications))
        item(
          l.settingsNotifications,
          l.menuGroupInbox,
          Icons.notifications_rounded,
          _K.moduleNotifications,
          AppPalette.featherGreen,
          () => c.push(NotificationsPaths.forRole(role)),
          'thong bao notifications',
        ),
      if (role == UserRole.teacher) ...[
        if (has(TenantModules.attendance))
          item(
            l.menuShortcutClassAttendance,
            l.menuGroupStudentsClass,
            Icons.fact_check_rounded,
            _K.moduleAttendance,
            AppPalette.brandGreen,
            () => c.push(AttendancePaths.teacher),
            'diem danh si so class attendance',
          ),
        if (has(TenantModules.pickups))
          item(
            l.menuShortcutStudentPickups,
            l.menuGroupStudentsClass,
            Icons.how_to_reg_rounded,
            _K.moduleSchool,
            AppPalette.orange,
            () => c.push('/teacher/pickups'),
            'don tra tre otp pickup',
          ),
        if (has(TenantModules.nutrition))
          item(
            l.menuShortcutClassMenuAllergies,
            l.menuGroupStudentsClass,
            Icons.restaurant_menu_rounded,
            _K.moduleMeal,
            AppPalette.beeDepth,
            () => c.push('/teacher/menu'),
            'thuc don di ung menu allergy',
          ),
        if (has(TenantModules.attendance))
          item(
            l.menuShortcutStudentLeaves,
            l.menuGroupStudentsClass,
            Icons.mail_outline_rounded,
            _K.moduleMessages,
            AppPalette.purple,
            () => c.push(LeaveRequestsPaths.teacherList),
            'don xin nghi student leave',
          ),
        if (has(TenantModules.students))
          item(
            l.menuShortcutStudents,
            l.rdMenuTeacherGroupClass,
            Icons.groups_rounded,
            _K.moduleSchool,
            AppPalette.macawBlue,
            () => c.go(AppPaths.teacherClass),
            'lop hoc hoc sinh danh sach lop class students',
          ),
        if (has(TenantModules.dailyCare)) ...[
          item(
            l.dailyCareTeacherTitle,
            l.rdMenuTeacherGroupCare,
            Icons.favorite_rounded,
            _K.moduleHealth,
            AppPalette.cardinalRed,
            () => c.go(AppPaths.teacherCare),
            'so cham soc daily care',
          ),
          item(
            l.rdMenuShortcutCareHistory,
            l.rdMenuShortcutCareHistorySub,
            Icons.history_rounded,
            _K.stickerBook,
            AppPalette.actionStrong,
            () => c.push('/teacher/care/history'),
            'lich su cham soc xem lai so lop care history',
          ),
        ],
        item(
          l.settingsPersonalProfile,
          l.rdMenuTeacherGroupPersonal,
          Icons.badge_outlined,
          _K.moduleProfile,
          AppPalette.macawBlue,
          () => c.push(AppPaths.personalProfile),
          'ho so ca nhan personal profile',
        ),
      ],
    ];
  }
}

/// Khối hiển thị lối tắt theo vai trò:
/// - Mặc định thu gọn 8 thẻ đầu dưới tiêu đề `settingsMenuAllShortcuts` + nút "Xem thêm".
/// - Khi Giáo viên mở rộng (`showAll == true` hoặc không truyền `onToggleShowAll`) và không gõ tìm kiếm:
///   hiển thị 3 nhóm có tiêu đề rõ ràng (`rdMenuTeacherGroupClass`, `rdMenuTeacherGroupCare`,
///   `rdMenuTeacherGroupPersonal`) cùng nút "Thu gọn".
/// - Với mọi vai trò khác hoặc khi đang gõ tìm kiếm: hiển thị lưới thẻ [FacebookShortcutCardGrid].
class FacebookAllShortcutsView extends StatelessWidget {
  const FacebookAllShortcutsView({
    super.key,
    required this.role,
    this.query = '',
    this.initialVisibleCount = 8,
    this.showAll = false,
    this.onToggleShowAll,
  });

  final UserRole role;
  final String query;
  final int initialVisibleCount;
  final bool showAll;
  final VoidCallback? onToggleShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final normalizedQuery = query.trim().toLowerCase();
    final showTeacherGroups =
        role == UserRole.teacher && normalizedQuery.isEmpty && (showAll || onToggleShowAll == null);

    if (showTeacherGroups) {
      final sections = FacebookAllShortcutsCatalog.teacherSections(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: l10n.settingsMenuAllShortcuts, topPadding: AppSpacing.sm),
          for (final section in sections) ...[
            AppSectionHeader(title: section.title, topPadding: AppSpacing.sm),
            FacebookShortcutCardGrid(items: section.items, showAll: true),
          ],
          if (onToggleShowAll != null) ...[
            const SizedBox(height: AppSpacing.xs),
            FacebookMoreButton(expanded: true, hiddenCount: 0, onTap: onToggleShowAll!),
          ],
        ],
      );
    }

    final allShortcuts = role == UserRole.teacher && normalizedQuery.isNotEmpty
        ? [for (final s in FacebookAllShortcutsCatalog.teacherSections(context)) ...s.items]
        : FacebookAllShortcutsCatalog.forRole(context, role);
    final filtered = normalizedQuery.isEmpty
        ? allShortcuts
        : allShortcuts.where((item) => item.matchesQuery(normalizedQuery)).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: normalizedQuery.isNotEmpty
              ? l10n.settingsMenuSearchResults(filtered.length)
              : l10n.settingsMenuAllShortcuts,
          topPadding: AppSpacing.sm,
        ),
        if (filtered.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.settingsMenuSearchEmpty(query),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          )
        else
          FacebookShortcutCardGrid(
            items: filtered,
            initialVisibleCount: initialVisibleCount,
            showAll: normalizedQuery.isNotEmpty || showAll,
            onToggleShowAll: normalizedQuery.isNotEmpty ? null : onToggleShowAll,
          ),
      ],
    );
  }
}
