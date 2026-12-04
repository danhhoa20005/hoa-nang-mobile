import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';

/// Bottom sheet xác nhận đóng / mở lại kỳ kế toán kèm thanh trượt **Lucian #462** ([LucianSlideConfirm]).
class AccountingPeriodSlideSheet extends StatefulWidget {
  const AccountingPeriodSlideSheet({super.key, required this.close});

  final bool close;

  @override
  State<AccountingPeriodSlideSheet> createState() => _AccountingPeriodSlideSheetState();
}

class _AccountingPeriodSlideSheetState extends State<AccountingPeriodSlideSheet> {
  final _reasonCtrl = TextEditingController();
  bool _canSlide = false;

  @override
  void initState() {
    super.initState();
    _reasonCtrl.addListener(_syncValidity);
  }

  void _syncValidity() {
    final next = _reasonCtrl.text.trim().length >= 10;
    if (next != _canSlide) setState(() => _canSlide = next);
  }

  @override
  void dispose() {
    _reasonCtrl
      ..removeListener(_syncValidity)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final close = widget.close;
    final remaining = 10 - _reasonCtrl.text.trim().length;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              close ? l10n.prinClosePeriodTitle : l10n.prinReopenPeriodTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: close ? LucianAlertTone.warning : LucianAlertTone.danger,
              icon: close ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
              title: close ? l10n.prinClosePeriodAlertTitle : l10n.prinReopenPeriodAlertTitle,
              message: close ? l10n.prinClosePeriodAlertMsg : l10n.prinReopenPeriodAlertMsg,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.prinPeriodReasonMin10,
              controller: _reasonCtrl,
              maxLines: 3,
              hint: close ? l10n.prinClosePeriodReasonHint : l10n.prinReopenPeriodReasonHint,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _canSlide ? l10n.prinSlideReadyHint : l10n.prinSlideNeedMoreChars(remaining),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              label: close ? l10n.prinSlideToClosePeriod : l10n.prinSlideToReopenPeriod,
              confirmedLabel: close ? l10n.prinPeriodClosedConfirmed : l10n.prinPeriodReopenedConfirmed,
              destructive: !close,
              enabled: _canSlide,
              onConfirmed: () => Navigator.of(context).pop(_reasonCtrl.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}
