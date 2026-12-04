import 'package:flutter/material.dart';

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

/// Khối "Truy cập nhanh" dạng lưới quản lý 3×2 chuẩn Hoa Nắng ([HnQuickTileGrid]):
/// thẻ trắng bo tròn, ô icon 3D pastel 40×40 ở trên, nhãn gọn ở dưới; tự co 2 cột ở màn hẹp/chữ 200%.
class ParentHomeQuickAccess extends StatelessWidget {
  const ParentHomeQuickAccess({super.key, required this.onNavigate, this.onSwitchTab});

  final ValueChanged<String> onNavigate;
  final ValueChanged<String>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final act = context.activityColors;
    final goTab = onSwitchTab ?? onNavigate;

    final candidates = [
      (
        TenantModules.attendance,
        HnQuickTileItem(
          label: l10n.parentHomeQuickLeave,
          icon: Icons.edit_calendar_rounded,
          imageAsset: AppAssets.featureLeave,
          tintContainer: act.attendance.container,
          tintForeground: act.attendance.foreground,
          onTap: () => onNavigate('/parent/leave-requests'),
        ),
      ),
      (
        TenantModules.attendance,
        HnQuickTileItem(
          label: l10n.parentHomeQuickAttendance,
          icon: Icons.event_available_rounded,
          imageAsset: AppAssets.featureAttendance,
          tintContainer: act.care.container,
          tintForeground: act.care.foreground,
          onTap: () => onNavigate('/parent/attendance'),
        ),
      ),
      (
        TenantModules.finance,
        HnQuickTileItem(
          label: l10n.parentHomeQuickTuition,
          icon: Icons.receipt_long_rounded,
          imageAsset: AppAssets.featureTuition,
          tintContainer: act.sleep.container,
          tintForeground: act.sleep.foreground,
          onTap: () => onNavigate('/parent/tuition'),
        ),
      ),
      (
        TenantModules.nutrition,
        HnQuickTileItem(
          label: l10n.parentHomeQuickMenu,
          icon: Icons.restaurant_rounded,
          imageAsset: AppAssets.featureNutrition,
          tintContainer: act.meal.container,
          tintForeground: act.meal.foreground,
          onTap: () => onNavigate('/parent/menu'),
        ),
      ),
      (
        TenantModules.dailyCare,
        HnQuickTileItem(
          label: l10n.parentHomeQuickCare,
          icon: Icons.volunteer_activism_rounded,
          imageAsset: AppAssets.featureDailyCare,
          tintContainer: act.learning.container,
          tintForeground: act.learning.foreground,
          onTap: () => goTab(AppPaths.parentCare),
        ),
      ),
      (
        TenantModules.pickups,
        HnQuickTileItem(
          label: l10n.parentHomeQuickPickups,
          icon: Icons.directions_walk_rounded,
          imageAsset: AppAssets.featurePickup,
          tintContainer: act.emotion.container,
          tintForeground: act.emotion.foreground,
          onTap: () => goTab(AppPaths.parentPickup),
        ),
      ),
      (
        TenantModules.students,
        HnQuickTileItem(
          label: l10n.parentHomeQuickProfile,
          icon: Icons.child_care_rounded,
          imageAsset: HoaNangKitAssets.moduleProfile,
          tintContainer: act.learning.container,
          tintForeground: act.learning.foreground,
          onTap: () => onNavigate('/parent/profile'),
        ),
      ),
      (
        TenantModules.students,
        HnQuickTileItem(
          label: l10n.parentHomeQuickHealthGrowth,
          icon: Icons.health_and_safety_rounded,
          imageAsset: HoaNangKitAssets.moduleHealth,
          tintContainer: act.care.container,
          tintForeground: act.care.foreground,
          onTap: () => onNavigate('/parent/health'),
        ),
      ),
      (
        TenantModules.feedback,
        HnQuickTileItem(
          label: l10n.parentHomeQuickSchoolFeedback,
          icon: Icons.rate_review_rounded,
          imageAsset: HoaNangKitAssets.moduleMessages,
          tintContainer: act.meal.container,
          tintForeground: act.meal.foreground,
          onTap: () => onNavigate(FeedbackPaths.parentList),
        ),
      ),
    ];

    final enabled = [
      for (final (module, item) in candidates)
        if (isTenantModuleEnabled(context, module)) item,
    ];
    if (enabled.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.parentHomeQuickAccessTitle, topPadding: AppSpacing.md),
        HnQuickTileGrid(items: enabled, columns: 3),
      ],
    );
  }
}
