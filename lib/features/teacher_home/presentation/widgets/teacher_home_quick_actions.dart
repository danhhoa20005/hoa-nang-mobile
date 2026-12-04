import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../teacher_home_routes.dart';

/// Khối "Thao tác nhanh" dạng lưới 3×2 thẻ trắng sắc nét ([HnQuickTileGrid])
/// với bộ icon 3D PNG Hoa Nắng (`HnIconPod`) cho 6 nghiệp vụ chính của giáo viên.
class TeacherQuickActionsSection extends StatelessWidget {
  const TeacherQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final act = context.activityColors;

    final allItems = <(HnQuickTileItem, List<String>)>[
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickAttendance,
          icon: Icons.event_available_rounded,
          imageAsset: AppAssets.featureAttendance,
          tintContainer: act.care.container,
          tintForeground: act.care.foreground,
          onTap: () => context.push(TeacherHomePaths.attendance),
        ),
        const [TenantModules.attendance],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickCare,
          icon: Icons.volunteer_activism_rounded,
          imageAsset: AppAssets.featureDailyCare,
          tintContainer: act.meal.container,
          tintForeground: act.meal.foreground,
          onTap: () => context.go(TeacherHomePaths.careTab),
        ),
        const [TenantModules.dailyCare],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickPickups,
          icon: Icons.directions_walk_rounded,
          imageAsset: AppAssets.featurePickup,
          tintContainer: act.sleep.container,
          tintForeground: act.sleep.foreground,
          onTap: () => context.push(TeacherHomePaths.pickups),
        ),
        const [TenantModules.pickups],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickClassMenu,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: HoaNangKitAssets.moduleMeal,
          tintContainer: act.meal.container,
          tintForeground: act.meal.foreground,
          onTap: () => context.push(TeacherHomePaths.menu),
        ),
        const [TenantModules.nutrition],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickLeaveRequests,
          icon: Icons.event_busy_rounded,
          imageAsset: HoaNangKitAssets.moduleCalendar,
          tintContainer: act.sleep.container,
          tintForeground: act.sleep.foreground,
          onTap: () => context.push(TeacherHomePaths.leaveRequests),
        ),
        const [TenantModules.attendance],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickAnnouncement,
          icon: Icons.campaign_rounded,
          imageAsset: AppAssets.featureAnnouncements,
          tintContainer: act.learning.container,
          tintForeground: act.learning.foreground,
          onTap: () => context.push(TeacherHomePaths.announcementNew),
        ),
        TenantModules.announcementsAnyOf,
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickStudentList,
          icon: Icons.groups_rounded,
          imageAsset: AppAssets.careActivity,
          tintContainer: act.attendance.container,
          tintForeground: act.attendance.foreground,
          onTap: () => context.go(AppPaths.teacherClass),
        ),
        const [TenantModules.students, TenantModules.classrooms],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickTimekeeping,
          icon: Icons.fingerprint_rounded,
          imageAsset: AppAssets.featureStaffTimekeeping,
          tintContainer: act.emotion.container,
          tintForeground: act.emotion.foreground,
          onTap: () => context.push(TeacherHomePaths.timekeeping),
        ),
        const [TenantModules.timekeeping, TenantModules.hr],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickWorkSchedule,
          icon: Icons.calendar_month_rounded,
          imageAsset: HoaNangKitAssets.moduleSchool,
          tintContainer: act.care.container,
          tintForeground: act.care.foreground,
          onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.teacher)),
        ),
        const [TenantModules.hr],
      ),
    ];

    final enabledItems = [
      for (final (tile, modules) in allItems)
        if (isAnyTenantModuleEnabled(context, modules)) tile,
    ];
    if (enabledItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.teacherHomeQuickSectionTitle, topPadding: AppSpacing.md),
        HnQuickTileGrid(items: enabledItems, columns: 3),
      ],
    );
  }
}
