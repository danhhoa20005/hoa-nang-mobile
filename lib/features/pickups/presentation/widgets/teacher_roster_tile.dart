import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';

/// Một hàng học sinh trên danh sách bàn giao trả trẻ của giáo viên.
///
/// SAFETY: khi bề rộng nhỏ (`< 360dp`) hoặc cỡ chữ phóng lớn (`>= 1.35x`), nút
/// bàn giao/hoàn tác được tách xuống dòng riêng bên dưới để tên đầy đủ của bé
/// không bao giờ bị ép hẹp gây nhầm học sinh.
class TeacherRosterTile extends StatelessWidget {
  const TeacherRosterTile({
    super.key,
    required this.item,
    required this.busy,
    required this.allowUndo,
    required this.onHandover,
    required this.onUndo,
  });

  final PickupRosterItem item;
  final bool busy;
  final bool allowUndo;
  final VoidCallback onHandover;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final attendance = StatusPresentation.attendance(context, item.attendanceStatus);
    final scheduled = item.scheduledPickup;
    final subtitleParts = <String>[
      if (item.studentCode.isNotEmpty) item.studentCode,
      if (item.departed && item.departedPickerName.isNotEmpty)
        l10n.pickupsDepartedBy(
          [
            item.departedPickerName,
            if (item.departedRelationship.isNotEmpty) '(${item.departedRelationship})',
          ].join(' '),
        ),
      if (item.departed && item.departedAt != null) Formatters.time(item.departedAt),
      if (item.departed && item.departedConfirmedBy.isNotEmpty) item.departedConfirmedBy,
    ];
    final subtitle = subtitleParts.isEmpty ? null : subtitleParts.join(' · ');
    final badges = <Widget>[
      attendance.chip(dense: true),
      if (item.departed)
        StatusPresentation.request(context, 'confirmed').chip(dense: true)
      else if (item.hasActiveSchedule && scheduled != null)
        AppStatusChip(
          label: l10n.pickupsScheduledBadge(scheduled.picker.fullName),
          tone: StatusTone.info,
          icon: Icons.event_available_outlined,
          dense: true,
        ),
    ];
    final cardOnTap = (!item.departed && !busy) ? onHandover : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < 360 || textScale >= 1.35;
        final actionButton = _buildActionButton(context, expand: stacked);

        if (!stacked) {
          return StudentCard(
            name: item.fullName,
            subtitle: subtitle,
            badges: badges,
            trailing: actionButton,
            onTap: cardOnTap,
          );
        }

        return AppCard(
          onTap: cardOnTap,
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppAvatar(name: item.fullName),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.fullName, style: theme.textTheme.titleSmall),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        if (badges.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (actionButton != null) ...[const SizedBox(height: AppSpacing.sm), actionButton],
            ],
          ),
        );
      },
    );
  }

  Widget? _buildActionButton(BuildContext context, {required bool expand}) {
    final l10n = context.l10n;
    if (item.departed) {
      if (!allowUndo) return null;
      return AppButton(
        label: l10n.pickupsUndoAction,
        variant: AppButtonVariant.outlined,
        expand: expand,
        onPressed: busy ? null : onUndo,
      );
    }
    return AppButton(
      label: l10n.pickupsHandoverAction,
      variant: AppButtonVariant.tonal,
      expand: expand,
      onPressed: busy ? null : onHandover,
    );
  }
}
