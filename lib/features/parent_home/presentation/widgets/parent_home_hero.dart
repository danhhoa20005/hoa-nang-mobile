import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pastel_quick_tile.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../core/widgets/storybook_hero_banner.dart';
import '../../../../core/widgets/storybook_sections.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Chọn lời chào theo giờ trường (UTC+7).
String greetingForHour(BuildContext context, int hour) {
  final l10n = context.l10n;
  if (hour < 12) return l10n.greetingMorning;
  if (hour < 18) return l10n.greetingAfternoon;
  return l10n.greetingEvening;
}

/// Khối đầu trang chủ phụ huynh 3D Clay Cartoon × Web Khoa:
/// cảnh cô bé + ông mặt trời + đồi hoa cúc tràn viền, lời chào rõ nét bên trái
/// và thẻ thông tin bé kèm trạng thái điểm danh hôm nay chồng mềm lên mép đồi cỏ.
class ParentHomeStoryHero extends StatelessWidget {
  const ParentHomeStoryHero({
    super.key,
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onNavigate,
    required this.onSwitchTab,
    this.attendance,
    this.showAttendance = true,
    this.onAttendanceTap,
    this.clock,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;
  final HomeSectionState<TodayAttendance>? attendance;
  final bool showAttendance;
  final VoidCallback? onAttendanceTap;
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
      heroImageAsset: AppAssets.heroParentClay,
      greeting: greeting,
      displayName: parentName,
      schoolSubtitle: schoolName.isEmpty ? null : schoolName,
      unreadCount: unreadCount,
      notificationsTooltip: l10n.parentHomeNotificationsTooltip,
      notificationsSemanticLabel: bellLabel,
      onNotificationsTap: onNotificationsTap,
      onChatTap: canChat ? () => onSwitchTab(AppPaths.parentMessages) : null,
      chatTooltip: l10n.parentHomeChatTooltip,
      overlappingCard: _ParentChildStatusCard(
        attendance: attendance,
        showAttendance: showAttendance,
        onAttendanceTap: onAttendanceTap ?? () => onNavigate('/parent/attendance'),
      ),
    );
  }
}

/// Thẻ trắng bo tròn nổi hiển thị bé đang chọn, lớp học và huy hiệu trạng thái đến trường hôm nay.
/// UX-05 / UX-06: không hiện dấu kiểm xanh khi `attendance.data == null`.
class _ParentChildStatusCard extends StatelessWidget {
  const _ParentChildStatusCard({required this.attendance, required this.showAttendance, required this.onAttendanceTap});

  final HomeSectionState<TodayAttendance>? attendance;
  final bool showAttendance;
  final VoidCallback onAttendanceTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final semantic = context.semantic;
    final locale = Localizations.localeOf(context).languageCode;
    final attData = attendance?.data;

    final (IconData pillIcon, Color pillBg, Color pillFg) = switch (attData?.status) {
      'present' => (Icons.check_rounded, semantic.successContainer, semantic.success),
      'late' => (Icons.schedule_rounded, semantic.warningContainer, semantic.warning),
      'absent' || 'absent_permission' => (Icons.event_busy_rounded, semantic.dangerContainer, semantic.danger),
      _ => (Icons.schedule_outlined, semantic.neutralContainer, semantic.neutral),
    };

    final statusLabel = StatusPresentation.attendance(context, attData?.status).label;
    final checkInTimeText = attData?.checkInTime != null ? Formatters.time(attData!.checkInTime, locale) : null;

    return BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
      builder: (context, state) {
        final child = state.selected;
        if (child == null) return const SizedBox.shrink();
        final onCardTap = state.hasMultiple ? () => showChildPicker(context) : onAttendanceTap;
        final childTitle = child.className.isNotEmpty ? '${child.fullName} · ${child.className}' : child.fullName;

        return Semantics(
          button: true,
          label: state.hasMultiple ? context.l10n.studentsSwitchChild : childTitle,
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.85 : 0.7)),
              boxShadow: isDark
                  ? null
                  : const [BoxShadow(color: AppPalette.dockShadow, blurRadius: 22, offset: Offset(0, 8))],
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onCardTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md - 2, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.primaryContainer,
                            border: Border.all(
                              color: isDark ? AppPalette.darkBorder : theme.colorScheme.primaryContainer,
                              width: 2.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            AppAssets.childDayMascot,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Icon(Icons.child_care_rounded, color: theme.colorScheme.primary, size: 30),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              child.fullName,
                              style: theme.textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (child.className.isNotEmpty)
                              Text(
                                child.className,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (showAttendance) ...[
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: pillBg, borderRadius: AppRadius.chip),
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  children: [
                                    Icon(pillIcon, size: 15, color: pillFg),
                                    Text(
                                      statusLabel,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: pillFg,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (checkInTimeText != null)
                                      Text(
                                        '· $checkInTimeText',
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: pillFg,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        state.hasMultiple ? Icons.keyboard_arrow_down_rounded : Icons.chevron_right_rounded,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Mục "Tiện ích nhanh" gồm các thẻ trắng bo tròn nổi với icon 3D Clay (tự lọc theo TenantModules).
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
        Icons.volunteer_activism_rounded,
        AppAssets.featureDailyCare,
        AppAssets.clayIconCareBook,
        l10n.parentHomeQuickCare,
        QuickTileTone.peach,
        () => goTab(AppPaths.parentCare),
        TenantModules.dailyCare,
      ),
      (
        Icons.event_available_rounded,
        AppAssets.featureAttendance,
        AppAssets.clayIconAttendance,
        l10n.parentHomeQuickAttendance,
        QuickTileTone.mint,
        () => onNavigate('/parent/attendance'),
        TenantModules.attendance,
      ),
      (
        Icons.directions_walk_rounded,
        AppAssets.featurePickup,
        AppAssets.clayIconPickup,
        l10n.parentHomeQuickPickups,
        QuickTileTone.lavender,
        () => goTab(AppPaths.parentPickup),
        TenantModules.pickups,
      ),
      (
        Icons.receipt_long_rounded,
        AppAssets.featureTuition,
        AppAssets.clayIconTuition,
        l10n.parentHomeQuickTuition,
        QuickTileTone.sky,
        () => onNavigate('/parent/tuition'),
        TenantModules.finance,
      ),
      (
        Icons.restaurant_rounded,
        AppAssets.featureNutrition,
        AppAssets.clayIconMenu,
        l10n.parentHomeQuickMenu,
        QuickTileTone.rose,
        () => onNavigate('/parent/menu'),
        TenantModules.nutrition,
      ),
      (
        Icons.health_and_safety_rounded,
        AppAssets.featureHealth,
        AppAssets.clayBentoHealth,
        l10n.parentHomeQuickHealth,
        QuickTileTone.aqua,
        () => onNavigate('/parent/health'),
        TenantModules.students,
      ),
      (
        Icons.edit_calendar_rounded,
        AppAssets.featureLeave,
        AppAssets.clayIconLeave,
        l10n.parentHomeQuickLeave,
        QuickTileTone.pink,
        () => onNavigate('/parent/leave-requests'),
        TenantModules.attendance,
      ),
      (
        Icons.forum_rounded,
        AppAssets.featureFeedback,
        AppAssets.clayIconFeedback,
        l10n.parentHomeQuickFeedback,
        QuickTileTone.periwinkle,
        () => onNavigate('/parent/feedback'),
        TenantModules.feedback,
      ),
    ];

    final actions = [
      for (final item in allItems)
        if (isTenantModuleEnabled(context, item.$7))
          PastelQuickAction(
            icon: item.$1,
            svgAsset: item.$2,
            rasterAsset: item.$3,
            label: item.$4,
            tone: item.$5,
            onTap: item.$6,
          ),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StorybookSectionHeader(
          title: l10n.parentHomeQuickAccessTitle,
          icon: Icons.grid_view_rounded,
          iconColor: AppPalette.parentPrimary,
          svgAsset: AppAssets.featureDailyCare,
        ),
        PastelQuickGridCard(items: actions, clayStyle: true, semanticLabel: l10n.parentHomeQuickAccessTitle),
      ],
    );
  }
}
