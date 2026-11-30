import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';

/// Phần đầu màn hình Hôm nay: lời chào theo giờ + tên GV, ngày hôm nay,
/// nút chọn lớp và chuông thông báo kèm badge chưa đọc.
class TeacherHomeHeader extends StatelessWidget {
  const TeacherHomeHeader({super.key, required this.unreadCount, this.lastUpdated, this.now});

  final int unreadCount;
  final DateTime? lastUpdated;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final current = now ?? SchoolTime.now();
    final teacherName = context.select<AuthBloc, String>((b) => b.state.session?.user.displayName ?? '');
    final greeting = _greetingForHour(context, current.hour);
    final headline = teacherName.isEmpty ? greeting : '$greeting, $teacherName';

    return AppCard(
      color: theme.colorScheme.primaryContainer,
      padding: AppSpacing.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.weekdayDate(current, locale),
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      headline,
                      style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _NotificationBellButton(unreadCount: unreadCount),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: AppRadius.input),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: const ClassSwitcher(),
                ),
              ),
              if (lastUpdated != null) ...[
                const SizedBox(width: AppSpacing.sm),
                LastUpdatedLabel(time: lastUpdated, color: theme.colorScheme.onPrimaryContainer),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _greetingForHour(BuildContext context, int hour) {
    final l10n = context.l10n;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semanticLabel = unreadCount > 0
        ? l10n.teacherHomeNotificationsUnread(unreadCount)
        : l10n.teacherHomeNotificationsTooltip;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.input,
        child: IconButton(
          tooltip: l10n.teacherHomeNotificationsTooltip,
          onPressed: () async {
            await context.push<void>(TeacherHomePaths.notifications);
            if (!context.mounted) return;
            try {
              context.read<TeacherHomeBloc>().add(const TeacherHomeRefreshed());
            } on ProviderNotFoundException {
              // NOTE: widget dựng độc lập trong test không có TeacherHomeBloc.
            }
          },
          icon: Badge.count(
            count: unreadCount,
            isLabelVisible: unreadCount > 0,
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
      ),
    );
  }
}

/// (f) Khối truy cập nhanh tới 5 tác vụ thường ngày của giáo viên.
class TeacherQuickActionsSection extends StatelessWidget {
  const TeacherQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allActions = [
      (
        l10n.teacherHomeQuickAttendance,
        Icons.fact_check_outlined,
        () => context.push(TeacherHomePaths.attendance),
        TenantModules.attendance,
      ),
      (
        l10n.teacherHomeQuickCare,
        Icons.favorite_border_rounded,
        // NOTE: Sổ chăm sóc là tab shell nên dùng `go` để chuyển nhánh thay vì push chồng.
        () => context.go(TeacherHomePaths.careTab),
        TenantModules.chat,
      ),
      (
        l10n.teacherHomeQuickPickups,
        Icons.directions_walk_rounded,
        () => context.push(TeacherHomePaths.pickups),
        TenantModules.pickups,
      ),
      (
        l10n.teacherHomeQuickAnnouncement,
        Icons.campaign_outlined,
        () => context.push(TeacherHomePaths.announcementNew),
        TenantModules.chat,
      ),
      (
        l10n.teacherHomeQuickMenu,
        Icons.restaurant_menu_rounded,
        () => context.push(TeacherHomePaths.menu),
        TenantModules.nutrition,
      ),
    ];
    final actions = [
      for (final a in allActions)
        if (isTenantModuleEnabled(context, a.$4)) a,
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final width = (constraints.maxWidth - AppSpacing.xs * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (label, icon, onTap, _) in actions)
              SizedBox(
                width: width,
                child: _QuickActionTile(label: label, icon: icon, onTap: onTap),
              ),
          ],
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch - AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: Icon(icon, size: AppSizes.iconSm, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(label, style: theme.textTheme.labelLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
