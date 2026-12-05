import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';
import 'pickup_record_card.dart';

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
    this.readOnly = false,
    this.onVerifyOtp,
  });

  final PickupRosterItem item;
  final bool busy;
  final bool allowUndo;
  final VoidCallback onHandover;
  final VoidCallback onUndo;
  final bool readOnly;
  final VoidCallback? onVerifyOtp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final attendance = StatusPresentation.attendance(context, item.attendanceStatus);
    final scheduled = item.scheduledPickup;
    final departedRel = PreschoolEnums.pickerRelationLabel(
      formatPickerRelationLabel(item.departedRelationship, 'vi'),
      locale,
    );
    final subtitleParts = <String>[
      if (item.studentCode.isNotEmpty) item.studentCode,
      if (item.departed && item.departedPickerName.isNotEmpty)
        l10n.pickupsDepartedBy([item.departedPickerName, if (departedRel.isNotEmpty) '($departedRel)'].join(' ')),
      if (item.departed && item.departedAt != null) Formatters.time(item.departedAt, locale),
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
    final cardOnTap = (!readOnly && !item.departed && !busy) ? onHandover : null;
    final canQuickOtp = !readOnly && !item.departed && onVerifyOtp != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < (canQuickOtp ? 400 : 360) || textScale >= 1.35;
        final actionButton = _buildActionButton(context, expand: stacked);

        if (!stacked) {
          final trailing = (canQuickOtp && actionButton != null)
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.rdPickupVerifyOtpBtn,
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      onPressed: busy ? null : onVerifyOtp,
                      icon: const Icon(Icons.pin_outlined),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    actionButton,
                  ],
                )
              : actionButton;
          return StudentCard(
            name: item.fullName,
            subtitle: subtitle,
            badges: badges,
            trailing: trailing,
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
              if (canQuickOtp) ...[
                const SizedBox(height: AppSpacing.xxs),
                TextButton.icon(
                  onPressed: busy ? null : onVerifyOtp,
                  icon: const Icon(Icons.pin_outlined, size: AppSizes.iconSm),
                  label: Text(l10n.rdPickupVerifyOtpBtn),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget? _buildActionButton(BuildContext context, {required bool expand}) {
    if (readOnly) return null;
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
