import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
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
    this.locked = false,
    this.onVerifyOtp,
  });

  final PickupRosterItem item;
  final bool busy;
  final bool allowUndo;
  final VoidCallback onHandover;
  final VoidCallback onUndo;
  final bool readOnly;
  final bool locked;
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
    final scheduledRel = scheduled == null
        ? ''
        : PreschoolEnums.pickerRelationLabel(formatPickerRelationLabel(scheduled.picker.relationship, 'vi'), locale);
    final scheduledLine = (!item.departed && item.hasActiveSchedule && scheduled != null)
        ? (scheduledRel.isNotEmpty
              ? l10n.ptUpPickupScheduledPickerLabel(scheduled.picker.fullName, scheduledRel)
              : l10n.pickupsScheduledBadge(scheduled.picker.fullName))
        : null;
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
      if (item.departed) StatusPresentation.request(context, 'confirmed').chip(dense: true),
    ];
    final disabled = busy || locked;
    final cardOnTap = (!readOnly && !item.departed && !disabled) ? onHandover : null;
    final canQuickOtp = !readOnly && !item.departed && onVerifyOtp != null;
    final showUndoRow = !readOnly && item.departed && allowUndo;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < (canQuickOtp ? 400 : 360) || textScale >= 1.35;
        final primaryHandoverBtn = (!readOnly && !item.departed)
            ? AppButton(
                label: l10n.pickupsHandoverAction,
                variant: AppButtonVariant.tonal,
                expand: stacked,
                onPressed: disabled ? null : onHandover,
              )
            : null;
        final undoRow = showUndoRow
            ? Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: l10n.pickupsUndoAction,
                    icon: Icons.undo_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: disabled ? null : onUndo,
                  ),
                ),
              )
            : null;

        if (!stacked && scheduledLine == null && undoRow == null) {
          final trailing = (canQuickOtp && primaryHandoverBtn != null)
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.rdPickupVerifyOtpBtn,
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      onPressed: disabled ? null : onVerifyOtp,
                      icon: const Icon(Icons.pin_outlined),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    primaryHandoverBtn,
                  ],
                )
              : primaryHandoverBtn;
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
                        if (scheduledLine != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.event_available_outlined, size: 16, color: theme.colorScheme.primary),
                              const SizedBox(width: AppSpacing.xxs),
                              Expanded(
                                child: Text(
                                  scheduledLine,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (badges.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
                        ],
                      ],
                    ),
                  ),
                  if (!stacked && primaryHandoverBtn != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    if (canQuickOtp) ...[
                      IconButton(
                        tooltip: l10n.rdPickupVerifyOtpBtn,
                        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                        onPressed: disabled ? null : onVerifyOtp,
                        icon: const Icon(Icons.pin_outlined),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                    ],
                    primaryHandoverBtn,
                  ],
                ],
              ),
              if (stacked && primaryHandoverBtn != null) ...[const SizedBox(height: AppSpacing.sm), primaryHandoverBtn],
              if (stacked && canQuickOtp) ...[
                const SizedBox(height: AppSpacing.xxs),
                TextButton.icon(
                  onPressed: disabled ? null : onVerifyOtp,
                  icon: const Icon(Icons.pin_outlined, size: AppSizes.iconSm),
                  label: Text(l10n.rdPickupVerifyOtpBtn),
                ),
              ],
              if (undoRow != null) ...[const Divider(height: AppSpacing.md), undoRow],
            ],
          ),
        );
      },
    );
  }
}
