import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem chi tiết đơn bổ sung / điều chỉnh chấm công (`HR08` — CHỈ XEM cho HR).
///
/// SECURITY: Quyền duyệt thuộc Hiệu trưởng — tuyệt đối KHÔNG hiển thị nút Phê duyệt / Từ chối.
Future<void> showHrCorrectionDetailSheet(
  BuildContext context, {
  required PendingCorrectionItem item,
  DailyTimekeepingRow? matchedDailyRow,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrCorrectionDetailSheet(item: item, matchedDailyRow: matchedDailyRow),
  );
}

class _HrCorrectionDetailSheet extends StatelessWidget {
  const _HrCorrectionDetailSheet({required this.item, this.matchedDailyRow});

  final PendingCorrectionItem item;
  final DailyTimekeepingRow? matchedDailyRow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final adjLabel = HrStatusDisplay.adjustmentTypeLabel(item.adjustmentType);
    final reqTypeLabel = HrStatusDisplay.adjustmentTypeLabel(item.requestType);
    final currentRecorded = matchedDailyRow != null
        ? l10n.hrOpsCheckInOutLine(
            Formatters.time(matchedDailyRow!.checkInTime),
            Formatters.time(matchedDailyRow!.checkOutTime),
          )
        : l10n.hrOpsCorrNoMatch;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(item.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${item.username.isNotEmpty ? '@${item.username} · ' : ''}'
              '${l10n.hrOpsCorrWorkDate(Formatters.date(item.workDate))}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: l10n.hrOpsPendingPrincipalFull, tone: StatusTone.warning, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(label: adjLabel, tone: StatusTone.info, dense: true),
              if (item.requestType.isNotEmpty && reqTypeLabel != adjLabel)
                AppStatusChip(label: reqTypeLabel, tone: StatusTone.neutral, dense: true),
              AppStatusChip(label: l10n.hrOpsCorrVersionChip(item.version), tone: StatusTone.neutral, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HrInfoLine(
                  icon: Icons.history_toggle_off_rounded,
                  label: l10n.hrOpsCorrCurrentPunchLabel,
                  value: currentRecorded,
                ),
                HrInfoLine(
                  icon: Icons.edit_calendar_outlined,
                  label: l10n.hrOpsCorrRequestedTimeLabel,
                  value: item.requestedTime.isNotEmpty ? item.requestedTime : Formatters.time(item.requestedAt),
                ),
                if (item.requestedAt != null)
                  HrInfoLine(
                    icon: Icons.schedule_rounded,
                    label: l10n.hrOpsCorrRequestedAtLabel,
                    value: Formatters.dateTime(item.requestedAt),
                  ),
                if (item.submittedAt != null)
                  HrInfoLine(
                    icon: Icons.send_outlined,
                    label: l10n.hrOpsCorrSubmittedAtLabel,
                    value: Formatters.dateTime(item.submittedAt),
                  ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  icon: Icons.notes_rounded,
                  label: l10n.hrOpsCorrFullReasonLabel,
                  value: item.reason.isNotEmpty ? item.reason : l10n.hrOpsNoReason,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.lock_outline_rounded,
            title: l10n.hrOpsPendingPrincipalFull,
            message: l10n.hrOpsCorrReadOnlyMsg,
          ),
        ],
      ),
    );
  }
}
