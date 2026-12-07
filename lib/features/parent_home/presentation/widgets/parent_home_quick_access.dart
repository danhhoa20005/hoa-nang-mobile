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

/// Khối "Truy cập nhanh" tinh gọn tối đa 6 lối vào không trùng lặp (`P-03`):
/// `Điểm danh`, `Thực đơn`, `Học phí`, `Sức khỏe & tăng trưởng`, `Đơn xin nghỉ`, `Góp ý nhà trường`
/// (loại bỏ `Sổ bé`, `Đón trẻ`, `Hồ sơ bé` vì đã có tab đáy và thẻ ngữ cảnh bé ở đầu trang).
class ParentHomeQuickAccess extends StatelessWidget {
  const ParentHomeQuickAccess({super.key, required this.onNavigate, this.onSwitchTab});

  final ValueChanged<String> onNavigate;
  final ValueChanged<String>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final act = context.activityColors;

    final candidates = [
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
