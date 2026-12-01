import 'package:flutter/material.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pastel_quick_tile.dart';
import '../../../../core/widgets/storybook_hero_banner.dart';
import '../../../students/presentation/widgets/child_switcher.dart';

/// Chọn lời chào theo giờ trường (UTC+7).
String greetingForHour(BuildContext context, int hour) {
  final l10n = context.l10n;
  if (hour < 12) return l10n.greetingMorning;
  if (hour < 18) return l10n.greetingAfternoon;
  return l10n.greetingEvening;
}

/// Khối đầu trang chủ phụ huynh: bầu trời – ngôi trường Hoa Nắng, lời chào,
/// pill chọn con nổi và thẻ lưới Truy cập nhanh 8 ô pastel chồng mềm lên đồi cỏ.
class ParentHomeStoryHero extends StatelessWidget {
  const ParentHomeStoryHero({
    super.key,
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onNavigate,
    required this.onSwitchTab,
    this.clock,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hour = SchoolTime.now(clock?.call()).hour;
    final greeting = '${greetingForHour(context, hour)},';
    final bellLabel = unreadCount > 0
        ? '${l10n.parentHomeNotificationsTooltip}, ${l10n.parentHomeUnreadCount(unreadCount)}'
        : l10n.parentHomeNotificationsTooltip;
    final canChat = isTenantModuleEnabled(context, TenantModules.chat);

    return StorybookHeroBanner(
      greeting: greeting,
      displayName: parentName,
      schoolSubtitle: schoolName.isEmpty ? null : schoolName,
      switcherPill: const ChildSwitcher(compact: true),
      unreadCount: unreadCount,
      notificationsTooltip: l10n.parentHomeNotificationsTooltip,
      notificationsSemanticLabel: bellLabel,
      onNotificationsTap: onNotificationsTap,
      onChatTap: canChat ? () => onSwitchTab(AppPaths.parentMessages) : null,
      chatTooltip: l10n.parentHomeChatTooltip,
      overlappingCard: ParentHomeQuickAccess(onNavigate: onNavigate, onSwitchTab: onSwitchTab),
    );
  }
}

/// Lưới 8 ô truy cập nhanh pastel Hoa Nắng (tự lọc theo TenantModules, tự co giãn 2–4 cột).
class ParentHomeQuickAccess extends StatelessWidget {
  const ParentHomeQuickAccess({super.key, required this.onNavigate, this.onSwitchTab});

  final ValueChanged<String> onNavigate;
  final ValueChanged<String>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final goTab = onSwitchTab ?? onNavigate;
    final allItems = [
      (
        Icons.event_available_rounded,
        AppAssets.featureAttendance,
        l10n.parentHomeQuickAttendance,
        QuickTileTone.mint,
        () => onNavigate('/parent/attendance'),
        TenantModules.attendance,
      ),
      (
        Icons.volunteer_activism_rounded,
        AppAssets.featureDailyCare,
        l10n.parentHomeQuickCare,
        QuickTileTone.peach,
        () => goTab(AppPaths.parentCare),
        TenantModules.dailyCare,
      ),
      (
        Icons.directions_walk_rounded,
        AppAssets.featurePickup,
        l10n.parentHomeQuickPickups,
        QuickTileTone.lavender,
        () => goTab(AppPaths.parentPickup),
        TenantModules.pickups,
      ),
      (
        Icons.restaurant_rounded,
        AppAssets.featureNutrition,
        l10n.parentHomeQuickMenu,
        QuickTileTone.rose,
        () => onNavigate('/parent/menu'),
        TenantModules.nutrition,
      ),
      (
        Icons.receipt_long_rounded,
        AppAssets.featureTuition,
        l10n.parentHomeQuickTuition,
        QuickTileTone.sky,
        () => onNavigate('/parent/tuition'),
        TenantModules.finance,
      ),
      (
        Icons.health_and_safety_rounded,
        AppAssets.featureHealth,
        l10n.parentHomeQuickHealth,
        QuickTileTone.aqua,
        () => onNavigate('/parent/health'),
        TenantModules.students,
      ),
      (
        Icons.edit_calendar_rounded,
        AppAssets.featureLeave,
        l10n.parentHomeQuickLeave,
        QuickTileTone.pink,
        () => onNavigate('/parent/leave-requests'),
        TenantModules.attendance,
      ),
      (
        Icons.forum_rounded,
        AppAssets.featureFeedback,
        l10n.parentHomeQuickFeedback,
        QuickTileTone.periwinkle,
        () => onNavigate('/parent/feedback'),
        TenantModules.feedback,
      ),
    ];

    final actions = [
      for (final item in allItems)
        if (isTenantModuleEnabled(context, item.$6))
          PastelQuickAction(icon: item.$1, svgAsset: item.$2, label: item.$3, tone: item.$4, onTap: item.$5),
    ];

    return PastelQuickGridCard(items: actions, semanticLabel: l10n.parentHomeQuickAccessTitle);
  }
}
