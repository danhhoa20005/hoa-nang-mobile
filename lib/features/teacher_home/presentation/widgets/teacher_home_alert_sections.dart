import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import 'teacher_home_sections.dart';

/// (c) Đơn xin nghỉ đang chờ duyệt của lớp (giáo viên CHỈ XEM, không duyệt).
class PendingLeavesSection extends StatelessWidget {
  const PendingLeavesSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<List<PendingLeaveItem>> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return TeacherSectionFrame<List<PendingLeaveItem>>(
      slice: slice,
      onRetry: onRetry,
      emptyMessage: l10n.teacherHomeNoPendingLeaves,
      builder: (context, items) {
        return AppCard(
          onTap: () => context.push(TeacherHomePaths.leaveRequests),
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppStatusChip(
                    label: l10n.teacherHomePendingLeavesCount(items.length),
                    tone: StatusTone.warning,
                    icon: Icons.event_busy_outlined,
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final item in items.take(3))
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(
                    '• ${item.studentName} (${Formatters.dateKeyDisplay(item.startDate)} → ${Formatters.dateKeyDisplay(item.endDate)})',
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// (d) Cảnh báo dị ứng / lưu ý dinh dưỡng của lớp.
class DietaryAlertsSection extends StatelessWidget {
  const DietaryAlertsSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<DietaryAlertsOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return TeacherSectionFrame<DietaryAlertsOverview>(
      slice: slice,
      onRetry: onRetry,
      builder: (context, data) {
        final hasAlerts = data.count > 0;
        return AppCard(
          color: hasAlerts ? semantic.warningContainer : null,
          onTap: () => context.push(TeacherHomePaths.menu),
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    hasAlerts ? Icons.warning_amber_rounded : Icons.restaurant_outlined,
                    color: hasAlerts ? semantic.warning : semantic.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      hasAlerts ? l10n.teacherHomeDietaryAlertsCount(data.count) : l10n.teacherHomeNoDietaryAlerts,
                      style: theme.textTheme.titleSmall?.copyWith(color: hasAlerts ? semantic.warning : null),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              if (data.blockedAllergens.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xxs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    for (final allergen in data.blockedAllergens)
                      AppStatusChip(
                        label: allergen,
                        tone: StatusTone.danger,
                        icon: Icons.no_food_outlined,
                        dense: true,
                      ),
                  ],
                ),
              ],
              if (data.alerts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                for (final student in data.alerts.take(3))
                  Text(
                    '• ${student.studentName}: ${[...student.allergens, if (student.medicalNote.isNotEmpty) student.medicalNote].join(', ')}',
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// (e) Việc cần làm trong ngày từ `/reports/dashboard` → `operationalAlerts`.
class OperationalAlertsSection extends StatelessWidget {
  const OperationalAlertsSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<List<OperationalAlert>> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return TeacherSectionFrame<List<OperationalAlert>>(
      slice: slice,
      onRetry: onRetry,
      emptyMessage: l10n.teacherHomeNoTasks,
      builder: (context, alerts) {
        return Column(
          children: [
            for (final alert in alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _OperationalAlertTile(alert: alert, theme: theme),
              ),
          ],
        );
      },
    );
  }
}

class _OperationalAlertTile extends StatelessWidget {
  const _OperationalAlertTile({required this.alert, required this.theme});

  final OperationalAlert alert;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (alert.severity) {
      'critical' => (StatusTone.danger, Icons.error_outline_rounded),
      'warning' => (StatusTone.warning, Icons.warning_amber_rounded),
      _ => (StatusTone.info, Icons.task_alt_rounded),
    };
    final (_, fg) = AppStatusChip.toneColors(context, tone);
    final destination = switch (alert.type) {
      'attendance' => TeacherHomePaths.attendance,
      'leave_request' => TeacherHomePaths.leaveRequests,
      'nutrition' => TeacherHomePaths.menu,
      _ => null,
    };
    return AppCard(
      onTap: destination == null ? null : () => context.push(destination),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (alert.title.isNotEmpty) Text(alert.title, style: theme.textTheme.titleSmall),
                if (alert.message.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    alert.message,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          if (destination != null) const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
