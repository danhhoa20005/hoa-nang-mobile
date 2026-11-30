import 'package:flutter/material.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/parent_home_entities.dart';

/// Chọn lời chào theo giờ trường (UTC+7).
String greetingForHour(BuildContext context, int hour) {
  final l10n = context.l10n;
  if (hour < 12) return l10n.greetingMorning;
  if (hour < 18) return l10n.greetingAfternoon;
  return l10n.greetingEvening;
}

/// Thanh tiêu đề đầu trang chủ phụ huynh: lời chào + tên phụ huynh + chuông thông báo.
class ParentHomeTopBar extends StatelessWidget {
  const ParentHomeTopBar({
    super.key,
    required this.parentName,
    required this.unreadCount,
    required this.onNotificationsTap,
    this.clock,
  });

  final String parentName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hour = SchoolTime.now(clock?.call()).hour;
    final greeting = greetingForHour(context, hour);
    final bellLabel = unreadCount > 0
        ? '${l10n.parentHomeNotificationsTooltip}, ${l10n.parentHomeUnreadCount(unreadCount)}'
        : l10n.parentHomeNotificationsTooltip;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (parentName.isNotEmpty)
                Text(parentName, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Semantics(
          button: true,
          label: bellLabel,
          child: IconButton.outlined(
            tooltip: l10n.parentHomeNotificationsTooltip,
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            onPressed: onNotificationsTap,
            icon: Badge.count(
              count: unreadCount,
              isLabelVisible: unreadCount > 0,
              maxCount: 99,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ),
      ],
    );
  }
}

/// Thẻ hero bé đang chọn kèm tên trường, lớp và nút chuyển bé (`ChildSwitcher`).
class ParentHomeHeroCard extends StatelessWidget {
  const ParentHomeHeroCard({super.key, required this.schoolName, required this.child, this.todayAttendance});

  final String schoolName;
  final StudentSummary child;
  final TodayAttendance? todayAttendance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      color: scheme.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school_outlined, size: AppSizes.iconSm, color: scheme.onPrimaryContainer),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  schoolName.isEmpty ? context.l10n.appName : schoolName,
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onPrimaryContainer),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const ChildSwitcher(),
          if (todayAttendance != null) ...[
            const SizedBox(height: AppSpacing.xs),
            StatusPresentation.attendance(context, todayAttendance!.status).chip(dense: true),
          ],
        ],
      ),
    );
  }
}

/// Lưới truy cập nhanh 6 lối tắt của phụ huynh, tự co giãn 2–3 cột ở 320dp và text scale 200%.
class ParentHomeQuickAccess extends StatelessWidget {
  const ParentHomeQuickAccess({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // NOTE: Đơn xin nghỉ mở danh sách `/parent/leave-requests` (có nút tạo mới)
    // để phụ huynh luôn theo dõi được trạng thái duyệt của mọi đơn.
    final allItems = [
      (Icons.event_busy_outlined, l10n.parentHomeQuickLeave, '/parent/leave-requests', TenantModules.attendance),
      (Icons.fact_check_outlined, l10n.parentHomeQuickAttendance, '/parent/attendance', TenantModules.attendance),
      (Icons.restaurant_menu_rounded, l10n.parentHomeQuickMenu, '/parent/menu', TenantModules.nutrition),
      (Icons.receipt_long_outlined, l10n.parentHomeQuickTuition, '/parent/tuition', TenantModules.finance),
      (Icons.favorite_border_rounded, l10n.parentHomeQuickHealth, '/parent/health', TenantModules.students),
      (Icons.forum_outlined, l10n.parentHomeQuickFeedback, '/parent/feedback', TenantModules.feedback),
    ];
    final items = [
      for (final item in allItems)
        if (isTenantModuleEnabled(context, item.$4)) item,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.parentHomeQuickAccessTitle),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = (constraints.maxWidth < 330 || textScale > 1.35) ? 2 : 3;
            const spacing = AppSpacing.xs;
            final width = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in items)
                  SizedBox(
                    width: width,
                    child: _QuickActionTile(icon: item.$1, label: item.$2, onTap: () => onNavigate(item.$3)),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm),
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch + 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: AppSizes.icon, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: theme.textTheme.labelMedium,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
