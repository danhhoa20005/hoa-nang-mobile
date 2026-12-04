import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet chi tiết hồ sơ phê duyệt (`PR03`) để Ban Giám hiệu xem đủ bối cảnh trước khi duyệt/từ chối.
Future<void> showPrincipalApprovalDetailSheet(
  BuildContext context, {
  required String title,
  required List<(String, String)> rows,
  String? subtitle,
  AppStatusChip? statusChip,
  List<ApprovalLineItem> lineItems = const [],
  Map<String, String> profileChanges = const {},
  int? maskedGrossSalary,
  int? maskedNetSalary,
  String? footerWarning,
  String? approveLabel,
  String? rejectLabel,
  VoidCallback? onApprove,
  VoidCallback? onReject,
}) {
  final l10n = context.l10n;
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ApprovalDetailSheetBody(
      title: title,
      subtitle: subtitle,
      statusChip: statusChip,
      rows: rows,
      lineItems: lineItems,
      profileChanges: profileChanges,
      maskedGrossSalary: maskedGrossSalary,
      maskedNetSalary: maskedNetSalary,
      footerWarning: footerWarning,
      approveLabel: approveLabel ?? l10n.commonApprove,
      rejectLabel: rejectLabel ?? l10n.commonReject,
      onApprove: onApprove,
      onReject: onReject,
    ),
  );
}

class _ApprovalDetailSheetBody extends StatefulWidget {
  const _ApprovalDetailSheetBody({
    required this.title,
    required this.rows,
    required this.lineItems,
    required this.profileChanges,
    required this.approveLabel,
    required this.rejectLabel,
    this.subtitle,
    this.statusChip,
    this.maskedGrossSalary,
    this.maskedNetSalary,
    this.footerWarning,
    this.onApprove,
    this.onReject,
  });

  final String title;
  final String? subtitle;
  final AppStatusChip? statusChip;
  final List<(String, String)> rows;
  final List<ApprovalLineItem> lineItems;
  final Map<String, String> profileChanges;
  final int? maskedGrossSalary;
  final int? maskedNetSalary;
  final String? footerWarning;
  final String approveLabel;
  final String rejectLabel;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  State<_ApprovalDetailSheetBody> createState() => _ApprovalDetailSheetBodyState();
}

class _ApprovalDetailSheetBodyState extends State<_ApprovalDetailSheetBody> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    final hasSalary = widget.maskedGrossSalary != null || widget.maskedNetSalary != null;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                        Text(
                          widget.subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (widget.statusChip != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(alignment: Alignment.centerLeft, child: widget.statusChip),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (k, v) in widget.rows) PrincipalKeyValueRow(label: k, value: v),
                  if (hasSalary) ...[
                    const Divider(height: AppSpacing.md),
                    if (widget.maskedGrossSalary != null)
                      PrincipalKeyValueRow(
                        label: l10n.prinFieldGrossSalary,
                        value: PrivacyMask.money(widget.maskedGrossSalary, revealed: _revealed),
                      ),
                    if (widget.maskedNetSalary != null)
                      PrincipalKeyValueRow(
                        label: l10n.prinFieldNetSalary,
                        value: PrivacyMask.money(widget.maskedNetSalary, revealed: _revealed),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: PrivacyRevealButton(
                        revealed: _revealed,
                        onToggle: () => setState(() => _revealed = !_revealed),
                        onAutoHide: () => setState(() => _revealed = false),
                        showLabel: l10n.prinShowSalaryAmount,
                        hideLabel: l10n.prinHideSalaryAmount,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.profileChanges.isNotEmpty) ...[
              AppSectionHeader(
                title: l10n.prinProfileChangesSectionHeader(widget.profileChanges.length),
                topPadding: AppSpacing.md,
              ),
              AppCard(
                child: Column(
                  children: [
                    for (final entry in widget.profileChanges.entries)
                      PrincipalKeyValueRow(label: PrincipalApprovalLabels.profileField(entry.key), value: entry.value),
                  ],
                ),
              ),
            ],
            if (widget.lineItems.isNotEmpty) ...[
              AppSectionHeader(
                title: l10n.prinLineItemsSectionHeader(widget.lineItems.length),
                topPadding: AppSpacing.md,
              ),
              for (final line in widget.lineItems) ...[
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.sm + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrincipalKeyValueRow(
                        label: '${line.name} (${line.quantity} ${line.unit})',
                        value: Formatters.money(line.estimatedCost),
                      ),
                      if (line.notes.isNotEmpty)
                        Text(
                          line.notes,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            if (widget.footerWarning != null && widget.footerWarning!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(widget.footerWarning!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            ],
            if (widget.onApprove != null || widget.onReject != null) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (widget.onReject != null)
                    Expanded(
                      child: AppButton(
                        label: widget.rejectLabel,
                        variant: AppButtonVariant.outlined,
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onReject!();
                        },
                      ),
                    ),
                  if (widget.onReject != null && widget.onApprove != null) const SizedBox(width: AppSpacing.xs),
                  if (widget.onApprove != null)
                    Expanded(
                      child: AppButton(
                        label: widget.approveLabel,
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onApprove!();
                        },
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
