import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';

/// Danh sách khách đang ở trong trường kèm nút **Check-out** 1 chạm.
class GuardInsideVisitorsSection extends StatelessWidget {
  const GuardInsideVisitorsSection({super.key, required this.visitors, required this.busy, required this.onCheckout});

  final List<GuardVisitor> visitors;
  final bool busy;
  final ValueChanged<GuardVisitor> onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (visitors.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: context.semantic.success),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: Text('Hiện không có khách ngoài nào đang ở trong khuôn viên trường.')),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final v in visitors) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(v.fullName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    'Gặp: ${v.hostName}${v.organization.isEmpty ? '' : ' · ${v.organization}'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: 'Vào ${Formatters.time(v.checkInAt)}',
                    tone: StatusTone.info,
                    dense: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(v.purpose, style: theme.textTheme.bodyMedium),
                if (v.badgeNumber.isNotEmpty || v.vehiclePlate.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (v.badgeNumber.isNotEmpty) 'Thẻ: ${v.badgeNumber}',
                      if (v.vehiclePlate.isNotEmpty) 'Biển số: ${v.vehiclePlate}',
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Check-out khách rời trường',
                  icon: Icons.logout_rounded,
                  variant: AppButtonVariant.outlined,
                  loading: busy,
                  onPressed: busy ? null : () => onCheckout(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

/// Dải sự kiện quét khuôn mặt / thẻ từ Hikvision gần nhất dạng [HnGroupedCard].
class GuardLiveScanStrip extends StatelessWidget {
  const GuardLiveScanStrip({super.key, required this.events});

  final List<GuardLiveScanEvent> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (events.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.face_retouching_natural_rounded, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: Text('Chưa ghi nhận lượt quét khuôn mặt gần đây từ thiết bị cổng.')),
          ],
        ),
      );
    }

    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);

    return HnGroupedCard(
      children: [
        for (final evt in events.take(6))
          HnGroupedRow(
            title: evt.fullName.isNotEmpty ? evt.fullName : evt.title,
            subtitle: [
              if (evt.message.isNotEmpty) evt.message,
              if (evt.className.isNotEmpty) evt.className,
              if (evt.deviceName.isNotEmpty) evt.deviceName,
            ].join(' · '),
            icon: evt.subjectType == 'STUDENT' ? Icons.child_care_rounded : Icons.face_rounded,
            tintContainer: evt.subjectType == 'STUDENT' ? sBg : pBg,
            tintForeground: evt.subjectType == 'STUDENT' ? sFg : pFg,
            trailing: evt.occurredAt == null
                ? null
                : AppStatusChip(label: Formatters.time(evt.occurredAt), tone: StatusTone.neutral, dense: true),
          ),
      ],
    );
  }
}
