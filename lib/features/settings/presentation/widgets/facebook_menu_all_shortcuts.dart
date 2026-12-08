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
import '../../settings_routes.dart';
import 'facebook_menu_cards.dart';
import 'facebook_menu_catalog.dart';

typedef _K = HoaNangKitAssets;
typedef _TK = StaffTimekeepingPaths;
typedef _PR = StaffPayrollPaths;

/// Một nhóm lối tắt có tiêu đề phân tách rõ trên Menu (dùng cho Phụ huynh và Giáo viên).
class FacebookShortcutSection {
  const FacebookShortcutSection({required this.title, required this.items});

  final String title;
  final List<FacebookMenuShortcut> items;
}

/// Danh mục thẻ 2 cột "Tất cả lối tắt" chuẩn Facebook Menu cho Phụ huynh và 6 vai trò Nhân sự.
abstract final class FacebookAllShortcutsCatalog {
  static FacebookMenuShortcut _entry({
    required String title,
    required String group,
    required IconData icon,
    required String imageAsset,
    required Color accentColor,
    required VoidCallback onTap,
    String keywords = '',
  }) => FacebookMenuShortcut(
    title: title,
    group: group,
    icon: icon,
    imageAsset: imageAsset,
    accentColor: accentColor,
    keywords: keywords,
    onTap: onTap,
  );

  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role) => switch (role) {
    UserRole.unsupported => const [],
    UserRole.parent => [for (final s in parentSections(c)) ...s.items],
    UserRole.teacher => [for (final s in teacherSections(c)) ...s.items],
    _ => _staff(c, role),
  };

  /// Danh sách đầy đủ khi tìm kiếm trong Menu (bổ sung cả các đích đến thuộc thanh tab dưới cùng).
  static List<FacebookMenuShortcut> searchShortcuts(BuildContext c, UserRole role) => switch (role) {
    UserRole.unsupported => const [],
    UserRole.parent => [...forRole(c, role), ..._parentShellTabShortcuts(c)],
    UserRole.teacher => [...forRole(c, role), ..._teacherShellTabShortcuts(c)],
    _ => forRole(c, role),
  };

  /// 5 nhóm Menu chuẩn P-12 cho Phụ huynh (không bao giờ trả nhóm rỗng):
  /// 1. Thông tin của bé (`ptUpMenuParentGroupChild`)
  /// 2. Sinh hoạt và học tập (`ptUpMenuParentGroupDaily`)
  /// 3. Tài chính (`ptUpMenuParentGroupFinance`)
  /// 4. Trao đổi và hỗ trợ (`ptUpMenuParentGroupComms`)
  /// 5. Tài khoản (`ptUpMenuParentGroupAccount`)
  static List<FacebookShortcutSection> parentSections(BuildContext c) {
    final l = c.l10n;
    const role = UserRole.parent;
    bool has(String m) => isTenantModuleEnabled(c, m);

    final childItems = <FacebookMenuShortcut>[
      if (has(TenantModules.students)) ...[
        _entry(
          title: l.settingsChildProfile,
          group: l.ptUpMenuParentGroupChild,
          icon: Icons.child_care_rounded,
          imageAsset: _K.moduleProfile,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push('/parent/profile'),
          keywords: 'be hoc sinh thong tin lich su lop child profile',
        ),
        _entry(
          title: l.settingsChildHealth,
          group: l.ptUpMenuParentGroupChild,
          icon: Icons.health_and_safety_rounded,
          imageAsset: _K.moduleHealth,
          accentColor: AppPalette.cardinalRed,
          onTap: () => c.push('/parent/health'),
          keywords: 'suc khoe di ung tang truong health allergy',
        ),
      ],
      if (isAnyTenantModuleEnabled(c, TenantModules.profileRequestsAnyOf))
        _entry(
          title: l.settingsProfileRequests,
          group: l.ptUpMenuParentGroupChild,
          icon: Icons.edit_note_rounded,
          imageAsset: _K.stickerBook,
          accentColor: AppPalette.purple,
          onTap: () => c.push(ProfileRequestsPaths.list),
          keywords: 'cap nhat ho so profile update',
        ),
    ];

    final dailyItems = <FacebookMenuShortcut>[
      if (has(TenantModules.attendance)) ...[
        _entry(
          title: l.menuShortcutMonthlyAttendance,
          group: l.ptUpMenuParentGroupDaily,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleAttendance,
          accentColor: AppPalette.featherGreen,
          onTap: () => c.push(AttendancePaths.parent),
          keywords: 'diem danh attendance',
        ),
        _entry(
          title: l.leaveRequestsTitle,
          group: l.ptUpMenuParentGroupDaily,
          icon: Icons.event_busy_rounded,
          imageAsset: _K.moduleCalendar,
          accentColor: AppPalette.orange,
          onTap: () => c.push(LeaveRequestsPaths.parentList),
          keywords: 'xin nghi phep leave request',
        ),
      ],
      if (has(TenantModules.nutrition))
        _entry(
          title: l.menuShortcutMenuNutrition,
          group: l.ptUpMenuParentGroupDaily,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: _K.moduleMeal,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push('/parent/menu'),
          keywords: 'thuc don bua an menu nutrition',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        _entry(
          title: l.settingsClassAnnouncements,
          group: l.ptUpMenuParentGroupDaily,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(AnnouncementsPaths.parentList),
          keywords: 'thong bao lop hoat dong lop announcements',
        ),
    ];

    final financeItems = <FacebookMenuShortcut>[
      if (has(TenantModules.finance))
        _entry(
          title: l.settingsTuition,
          group: l.ptUpMenuParentGroupFinance,
          icon: Icons.receipt_long_rounded,
          imageAsset: _K.moduleFees,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(TuitionPaths.parentList),
          keywords: 'hoc phi hoa don bien lai tuition invoice receipt',
        ),
    ];

    final commsItems = <FacebookMenuShortcut>[
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.ptUpMenuParentGroupComms,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.orange,
          onTap: () => c.push(NotificationsPaths.parent),
          keywords: 'thong bao notifications',
        ),
      if (has(TenantModules.feedback))
        _entry(
          title: l.settingsFeedback,
          group: l.ptUpMenuParentGroupComms,
          icon: Icons.rate_review_rounded,
          imageAsset: _K.moduleMessages,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push(FeedbackPaths.parentList),
          keywords: 'gop y phan hoi ho tro feedback',
        ),
    ];

    final accountItems = _accountItemsForRole(c, role, l.ptUpMenuParentGroupAccount);

    return [
      if (childItems.isNotEmpty) FacebookShortcutSection(title: l.ptUpMenuParentGroupChild, items: childItems),
      if (dailyItems.isNotEmpty) FacebookShortcutSection(title: l.ptUpMenuParentGroupDaily, items: dailyItems),
      if (financeItems.isNotEmpty) FacebookShortcutSection(title: l.ptUpMenuParentGroupFinance, items: financeItems),
      if (commsItems.isNotEmpty) FacebookShortcutSection(title: l.ptUpMenuParentGroupComms, items: commsItems),
      if (accountItems.isNotEmpty) FacebookShortcutSection(title: l.ptUpMenuParentGroupAccount, items: accountItems),
    ];
  }

  /// 4 nhóm Menu chuẩn T-12 cho Giáo viên (ưu tiên công việc lớp lên đầu, nhãn nhân sự không trùng lắp):
  /// 1. Công việc lớp học (`rdMenuTeacherGroupClass`)
  /// 2. Chăm sóc & bữa ăn (`rdMenuTeacherGroupCare`)
  /// 3. Công việc & hồ sơ cá nhân (`rdMenuTeacherGroupPersonal`)
  /// 4. Tài khoản (`ptUpMenuTeacherGroupAccount`)
  static List<FacebookShortcutSection> teacherSections(BuildContext c) {
    final l = c.l10n;
    const role = UserRole.teacher;
    bool has(String m) => isTenantModuleEnabled(c, m);

    final classItems = <FacebookMenuShortcut>[
      if (has(TenantModules.attendance)) ...[
        _entry(
          title: l.menuShortcutClassAttendance,
          group: l.rdMenuTeacherGroupClass,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleAttendance,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(AttendancePaths.teacher),
          keywords: 'diem danh hoc sinh si so class attendance',
        ),
        _entry(
          title: l.menuShortcutStudentLeaves,
          group: l.rdMenuTeacherGroupClass,
          icon: Icons.mail_outline_rounded,
          imageAsset: _K.moduleMessages,
          accentColor: AppPalette.purple,
          onTap: () => c.push(LeaveRequestsPaths.teacherList),
          keywords: 'don xin nghi cua tre hoc sinh student leave',
        ),
      ],
      if (has(TenantModules.pickups))
        _entry(
          title: l.menuShortcutStudentPickups,
          group: l.rdMenuTeacherGroupClass,
          icon: Icons.how_to_reg_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.orange,
          onTap: () => c.push('/teacher/pickups'),
          keywords: 'don tra tre ban giao otp pickup',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        _entry(
          title: l.settingsClassAnnouncements,
          group: l.rdMenuTeacherGroupClass,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(AnnouncementsPaths.forRole(role)),
          keywords: 'thong bao lop announcements',
        ),
    ];

    final careItems = <FacebookMenuShortcut>[
      if (has(TenantModules.nutrition))
        _entry(
          title: l.menuShortcutClassMenuAllergies,
          group: l.rdMenuTeacherGroupCare,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: _K.moduleMeal,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push('/teacher/menu'),
          keywords: 'thuc don suat an di ung menu allergy',
        ),
      if (has(TenantModules.dailyCare))
        _entry(
          title: l.rdMenuShortcutCareHistory,
          group: l.rdMenuTeacherGroupCare,
          icon: Icons.history_rounded,
          imageAsset: _K.stickerBook,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push('/teacher/care/history'),
          keywords: 'lich su cham soc nhat ky xem lai so lop care history',
        ),
    ];

    final personalItems = <FacebookMenuShortcut>[
      if (has(TenantModules.timekeeping))
        _entry(
          title: l.ptUpMenuTeacherStaffTimekeeping,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.fingerprint_rounded,
          imageAsset: _K.moduleGrowth,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(_TK.timekeepingFor(role)),
          keywords: 'cham cong giao vien bu cong giai trinh timekeeping',
        ),
      if (has(TenantModules.hr))
        _entry(
          title: l.settingsSchedule,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.calendar_month_rounded,
          imageAsset: _K.moduleCalendar,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(_TK.scheduleFor(role)),
          keywords: 'lich lam viec phan cong lich day schedule',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsTimesheets,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleAttendance,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push(_TK.timesheetsFor(role)),
          keywords: 'bang cong timesheet',
        ),
      if (has(TenantModules.reports))
        _entry(
          title: l.menuShortcutPrincipalTasks,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.assignment_turned_in_rounded,
          imageAsset: _K.moduleLearning,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(StaffTasksPaths.forRole(role)),
          keywords: 'nhiem vu giao viec tasks',
        ),
      if (has(TenantModules.hr)) ...[
        _entry(
          title: l.ptUpMenuTeacherStaffLeave,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.event_busy_rounded,
          imageAsset: _K.moduleCalendar,
          accentColor: AppPalette.cardinalRed,
          onTap: () => c.push(_PR.staffLeaveFor(role)),
          keywords: 'xin nghi ca nhan don nghi ca nhan staff leave',
        ),
        _entry(
          title: l.settingsPayroll,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.payments_rounded,
          imageAsset: _K.moduleFees,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push(_PR.payrollFor(role)),
          keywords: 'phieu luong luong payroll',
        ),
      ],
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsInternalNotices,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.announcement_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.purple,
          onTap: () => c.push(_TK.internalNoticesFor(role)),
          keywords: 'thong bao noi bo internal notices',
        ),
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.rdMenuTeacherGroupPersonal,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.featherGreen,
          onTap: () => c.push(NotificationsPaths.forRole(role)),
          keywords: 'thong bao notifications',
        ),
    ];

    final accountItems = _accountItemsForRole(c, role, l.ptUpMenuTeacherGroupAccount);

    return [
      if (classItems.isNotEmpty) FacebookShortcutSection(title: l.rdMenuTeacherGroupClass, items: classItems),
      if (careItems.isNotEmpty) FacebookShortcutSection(title: l.rdMenuTeacherGroupCare, items: careItems),
      if (personalItems.isNotEmpty) FacebookShortcutSection(title: l.rdMenuTeacherGroupPersonal, items: personalItems),
      if (accountItems.isNotEmpty) FacebookShortcutSection(title: l.ptUpMenuTeacherGroupAccount, items: accountItems),
    ];
  }

  static List<FacebookMenuShortcut> _accountItemsForRole(BuildContext c, UserRole role, String groupLabel) {
    final l = c.l10n;
    return [
      _entry(
        title: l.settingsPersonalProfile,
        group: groupLabel,
        icon: Icons.badge_outlined,
        imageAsset: _K.moduleProfile,
        accentColor: AppPalette.macawBlue,
        onTap: () => c.push(AppPaths.personalProfile),
        keywords: 'ho so ca nhan personal profile',
      ),
      _entry(
        title: l.passwordTitle,
        group: groupLabel,
        icon: Icons.key_outlined,
        imageAsset: _K.moduleSettings,
        accentColor: AppPalette.actionStrong,
        onTap: () => c.push(AppPaths.changePassword),
        keywords: 'mat khau doi mat khau password',
      ),
      _entry(
        title: l.settingsPrivacy,
        group: groupLabel,
        icon: Icons.privacy_tip_outlined,
        imageAsset: _K.mascotSearching,
        accentColor: AppPalette.brandGreen,
        onTap: () => c.push(SettingsPaths.privacyFor(role)),
        keywords: 'quyen rieng tu bao mat phap ly privacy',
      ),
      _entry(
        title: l.settingsTerms,
        group: groupLabel,
        icon: Icons.gavel_outlined,
        imageAsset: _K.stickerBook,
        accentColor: AppPalette.purple,
        onTap: () => c.push(SettingsPaths.termsFor(role)),
        keywords: 'dieu khoan su dung phap ly terms',
      ),
    ];
  }

  static List<FacebookMenuShortcut> _parentShellTabShortcuts(BuildContext c) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);
    return [
      if (has(TenantModules.dailyCare))
        _entry(
          title: l.navCareBook,
          group: l.ptUpMenuParentGroupDaily,
          icon: Icons.menu_book_rounded,
          imageAsset: _K.stickerBook,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.go(AppPaths.parentCare),
          keywords: 'so be nhat ky cham soc daily care book',
        ),
      if (has(TenantModules.pickups))
        _entry(
          title: l.navPickup,
          group: l.ptUpMenuParentGroupDaily,
          icon: Icons.directions_walk_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.orange,
          onTap: () => c.go(AppPaths.parentPickup),
          keywords: 'don tre nguoi don ho lich don otp pickup',
        ),
      if (has(TenantModules.chat))
        _entry(
          title: l.navMessages,
          group: l.ptUpMenuParentGroupComms,
          icon: Icons.chat_bubble_rounded,
          imageAsset: _K.moduleMessages,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.go(AppPaths.parentMessages),
          keywords: 'tin nhan trao doi giao vien chat messages',
        ),
    ];
  }

  static List<FacebookMenuShortcut> _teacherShellTabShortcuts(BuildContext c) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);
    return [
      if (has(TenantModules.students))
        _entry(
          title: l.navClass,
          group: l.rdMenuTeacherGroupClass,
          icon: Icons.groups_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.go(AppPaths.teacherClass),
          keywords: 'lop hoc hoc sinh danh sach lop class students',
        ),
      if (has(TenantModules.dailyCare))
        _entry(
          title: l.navCare,
          group: l.rdMenuTeacherGroupCare,
          icon: Icons.favorite_rounded,
          imageAsset: _K.moduleHealth,
          accentColor: AppPalette.cardinalRed,
          onTap: () => c.go(AppPaths.teacherCare),
          keywords: 'cham soc so cham soc lop daily care',
        ),
      if (has(TenantModules.chat))
        _entry(
          title: l.navMessages,
          group: l.rdMenuTeacherGroupClass,
          icon: Icons.chat_bubble_rounded,
          imageAsset: _K.moduleMessages,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.go(AppPaths.teacherMessages),
          keywords: 'tin nhan trao doi phu huynh chat messages',
        ),
    ];
  }

  static List<FacebookMenuShortcut> _staff(BuildContext c, UserRole role) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);

    return [
      if (has(TenantModules.timekeeping))
        _entry(
          title: l.settingsTimekeeping,
          group: l.menuGroupTimekeeping,
          icon: Icons.fingerprint_rounded,
          imageAsset: _K.moduleGrowth,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(_TK.timekeepingFor(role)),
          keywords: 'cham cong bu cong timekeeping',
        ),
      if (has(TenantModules.hr))
        _entry(
          title: l.settingsSchedule,
          group: l.menuGroupSchedule,
          icon: Icons.calendar_month_rounded,
          imageAsset: _K.moduleCalendar,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(_TK.scheduleFor(role)),
          keywords: 'lich lam viec phan cong schedule',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsTimesheets,
          group: l.menuGroupTimesheets,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleAttendance,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push(_TK.timesheetsFor(role)),
          keywords: 'bang cong timesheet',
        ),
      if (has(TenantModules.hr)) ...[
        _entry(
          title: l.settingsPayroll,
          group: l.menuGroupMyPayroll,
          icon: Icons.payments_rounded,
          imageAsset: _K.moduleFees,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push(_PR.payrollFor(role)),
          keywords: 'phieu luong payroll',
        ),
        if (role.canSubmitStaffLeave)
          _entry(
            title: l.settingsStaffLeave,
            group: l.menuGroupPersonalLeave,
            icon: Icons.event_busy_rounded,
            imageAsset: _K.moduleCalendar,
            accentColor: AppPalette.cardinalRed,
            onTap: () => c.push(_PR.staffLeaveFor(role)),
            keywords: 'don nghi ca nhan staff leave',
          ),
      ],
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsInternalNotices,
          group: l.menuGroupSchoolNews,
          icon: Icons.announcement_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.purple,
          onTap: () => c.push(_TK.internalNoticesFor(role)),
          keywords: 'thong bao noi bo internal notices',
        ),
      if (has(TenantModules.reports))
        _entry(
          title: role == UserRole.principal ? l.menuShortcutAssignDeptTasks : l.menuShortcutPrincipalTasks,
          group: l.menuGroupInternalWork,
          icon: Icons.assignment_turned_in_rounded,
          imageAsset: _K.moduleLearning,
          accentColor: AppPalette.macawBlue,
          onTap: () => role == UserRole.chef ? c.go(AppPaths.chefTasks) : c.push(StaffTasksPaths.forRole(role)),
          keywords: 'nhiem vu giao viec tasks',
        ),
      if (role == UserRole.principal && isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        _entry(
          title: l.settingsClassAnnouncements,
          group: l.menuGroupClassComms,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.orange,
          onTap: () => c.push(AnnouncementsPaths.forRole(role)),
          keywords: 'thong bao lop announcements',
        ),
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.menuGroupInbox,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.featherGreen,
          onTap: () => c.push(NotificationsPaths.forRole(role)),
          keywords: 'thong bao notifications',
        ),
    ];
  }
}

/// Khối hiển thị lối tắt theo vai trò:
/// - Phụ huynh (5 nhóm P-12) và Giáo viên (4 nhóm T-12) hiển thị theo nhóm mặc định để công việc lớp/bé luôn ở đầu.
/// - Hỗ trợ nút "Thu gọn" / "Xem thêm" tùy chọn giữ đúng thứ tự nhóm.
/// - Khi gõ tìm kiếm: bao gồm cả các đích đến thanh tab dưới cùng (`Sổ bé`, `Đón trẻ`, `Tin nhắn`, `Lớp học`, `Chăm sóc`).
class FacebookAllShortcutsView extends StatelessWidget {
  const FacebookAllShortcutsView({
    super.key,
    required this.role,
    this.query = '',
    this.initialVisibleCount = 8,
    this.showAll = true,
    this.onToggleShowAll,
  });

  final UserRole role;
  final String query;
  final int initialVisibleCount;
  final bool showAll;
  final VoidCallback? onToggleShowAll;

  static List<FacebookShortcutSection> _sliceSections(List<FacebookShortcutSection> sections, int limit) {
    final result = <FacebookShortcutSection>[];
    var remaining = limit;
    for (final section in sections) {
      if (remaining <= 0) break;
      final taken = section.items.take(remaining).toList(growable: false);
      if (taken.isNotEmpty) {
        result.add(FacebookShortcutSection(title: section.title, items: taken));
        remaining -= taken.length;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final normalizedQuery = query.trim().toLowerCase();
    final isGroupedRole = role == UserRole.parent || role == UserRole.teacher;

    if (isGroupedRole && normalizedQuery.isEmpty) {
      final sections = role == UserRole.parent
          ? FacebookAllShortcutsCatalog.parentSections(context)
          : FacebookAllShortcutsCatalog.teacherSections(context);
      final totalCount = sections.fold<int>(0, (sum, s) => sum + s.items.length);
      final isExpanded = showAll || totalCount <= initialVisibleCount;
      final visibleSections = isExpanded ? sections : _sliceSections(sections, initialVisibleCount);
      final hiddenCount = isExpanded ? 0 : (totalCount - initialVisibleCount);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: l10n.settingsMenuAllShortcuts, topPadding: AppSpacing.sm),
          for (final section in visibleSections) ...[
            AppSectionHeader(title: section.title, topPadding: AppSpacing.sm),
            FacebookShortcutCardGrid(items: section.items, showAll: true),
          ],
          if (onToggleShowAll != null && totalCount > initialVisibleCount) ...[
            const SizedBox(height: AppSpacing.xs),
            FacebookMoreButton(expanded: isExpanded, hiddenCount: hiddenCount, onTap: onToggleShowAll!),
          ],
        ],
      );
    }

    final candidates = normalizedQuery.isNotEmpty
        ? FacebookAllShortcutsCatalog.searchShortcuts(context, role)
        : FacebookAllShortcutsCatalog.forRole(context, role);
    final filtered = normalizedQuery.isEmpty
        ? candidates
        : candidates.where((item) => item.matchesQuery(normalizedQuery)).toList(growable: false);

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
