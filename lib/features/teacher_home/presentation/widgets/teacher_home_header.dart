import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pastel_quick_tile.dart';
import '../../../../core/widgets/storybook_hero_banner.dart';
import '../../../../core/widgets/storybook_sections.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';

/// Phần đầu màn hình Hôm nay giáo viên phong cách 3D Clay Cartoon × Web Khoa:
/// cô giáo vẫy tay + ngày hôm nay + thẻ trắng nổi chọn lớp chồng mềm lên mép đồi cỏ.
class TeacherHomeHeader extends StatelessWidget {
  const TeacherHomeHeader({super.key, required this.unreadCount, this.lastUpdated, this.now});

  final int unreadCount;
  final DateTime? lastUpdated;
  final DateTime? now;

  Future<void> _openNotifications(BuildContext context) async {
    await context.push<void>(TeacherHomePaths.notifications);
    if (!context.mounted) return;
    try {
      context.read<TeacherHomeBloc>().add(const TeacherHomeRefreshed());
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test không có TeacherHomeBloc.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final current = now ?? SchoolTime.now();
    final teacherName = context.select<AuthBloc, String>((b) => b.state.session?.user.displayName ?? '');
    final greeting = '${_greetingForHour(context, current.hour)},';
    final bellLabel = unreadCount > 0
        ? l10n.teacherHomeNotificationsUnread(unreadCount)
        : l10n.teacherHomeNotificationsTooltip;
    final canChat = isTenantModuleEnabled(context, TenantModules.chat);

    return StorybookHeroBanner(
      isTeacher: true,
      heroImageAsset: AppAssets.heroTeacherClay,
      greeting: greeting,
      displayName: teacherName.isEmpty ? l10n.teacherHomeTitle : teacherName,
      schoolSubtitle: Formatters.weekdayDate(current, locale),
      unreadCount: unreadCount,
      notificationsTooltip: l10n.teacherHomeNotificationsTooltip,
      notificationsSemanticLabel: bellLabel,
      onNotificationsTap: () => _openNotifications(context),
      onChatTap: canChat ? () => context.go(TeacherHomePaths.messagesTab) : null,
      chatTooltip: l10n.parentHomeChatTooltip,
      overlappingCard: const _TeacherClassFloatingCard(),
    );
  }

  String _greetingForHour(BuildContext context, int hour) {
    final l10n = context.l10n;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }
}

/// Thẻ chọn lớp nổi dạng pill lớn (đồng bộ mẫu Banana Teacher Home).
class _TeacherClassFloatingCard extends StatelessWidget {
  const _TeacherClassFloatingCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.classrooms != b.classrooms,
      builder: (context, state) {
        final selected = state.selected;
        if (selected == null) return const SizedBox.shrink();
        final countText = context.l10n.classroomsStudentCount(selected.studentCount);
        final title = selected.studentCount > 0 ? '${selected.name} · $countText' : selected.name;

        final card = Container(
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
              onTap: state.hasMultiple ? () => showClassPicker(context) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md - 2, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const AppSvg(
                          asset: AppAssets.featureAttendance,
                          size: 24,
                          fallbackIcon: Icons.groups_rounded,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selected.name,
                              style: theme.textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (selected.studentCount > 0)
                              Text(
                                countText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      if (state.hasMultiple)
                        Icon(Icons.keyboard_arrow_down_rounded, color: theme.colorScheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        if (!state.hasMultiple) return Semantics(label: title, child: card);
        return Semantics(button: true, label: context.l10n.classroomsSwitchClass, child: card);
      },
    );
  }
}

/// Khối "Tác vụ nhanh" dạng thẻ trắng bo tròn nổi kèm icon 3D Clay cho giáo viên.
class TeacherQuickActionsSection extends StatelessWidget {
  const TeacherQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allActions = [
      (
        l10n.teacherHomeQuickAttendance,
        Icons.event_available_rounded,
        AppAssets.featureAttendance,
        AppAssets.clayIconAttendance,
        QuickTileTone.mint,
        () => context.push(TeacherHomePaths.attendance),
        const [TenantModules.attendance],
      ),
      (
        l10n.teacherHomeQuickCare,
        Icons.volunteer_activism_rounded,
        AppAssets.featureDailyCare,
        AppAssets.clayIconCareBook,
        QuickTileTone.peach,
        // NOTE: Sổ chăm sóc là tab shell nên dùng `go` để chuyển nhánh thay vì push chồng.
        () => context.go(TeacherHomePaths.careTab),
        const [TenantModules.dailyCare],
      ),
      (
        l10n.teacherHomeQuickPickups,
        Icons.directions_walk_rounded,
        AppAssets.featurePickup,
        AppAssets.clayIconPickup,
        QuickTileTone.lavender,
        () => context.push(TeacherHomePaths.pickups),
        const [TenantModules.pickups],
      ),
      (
        l10n.teacherHomeQuickAnnouncement,
        Icons.campaign_rounded,
        AppAssets.featureAnnouncements,
        AppAssets.clayIconAnnouncement,
        QuickTileTone.sky,
        () => context.push(TeacherHomePaths.announcementNew),
        TenantModules.announcementsAnyOf,
      ),
      (
        l10n.teacherHomeQuickMenu,
        Icons.restaurant_rounded,
        AppAssets.featureNutrition,
        AppAssets.clayIconMenu,
        QuickTileTone.rose,
        () => context.push(TeacherHomePaths.menu),
        const [TenantModules.nutrition],
      ),
      (
        l10n.teacherHomeQuickTimekeeping,
        Icons.fingerprint_rounded,
        AppAssets.featureStaffTimekeeping,
        AppAssets.clayIconTimekeeping,
        QuickTileTone.periwinkle,
        () => context.push(TeacherHomePaths.timekeeping),
        const [TenantModules.hr],
      ),
    ];
    final items = [
      for (final (label, icon, svg, raster, tone, onTap, modules) in allActions)
        if (isAnyTenantModuleEnabled(context, modules))
          PastelQuickAction(icon: icon, svgAsset: svg, rasterAsset: raster, label: label, tone: tone, onTap: onTap),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StorybookSectionHeader(
          title: l10n.teacherHomeQuickActionsTitle,
          icon: Icons.bolt_rounded,
          iconColor: AppPalette.teacherPrimary,
          svgAsset: AppAssets.featureAnnouncements,
        ),
        PastelQuickGridCard(
          items: items,
          maxColumns: 3,
          clayStyle: true,
          semanticLabel: l10n.teacherHomeQuickActionsTitle,
        ),
      ],
    );
  }
}
