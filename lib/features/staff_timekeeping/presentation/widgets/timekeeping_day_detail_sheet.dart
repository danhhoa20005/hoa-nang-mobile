import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_timekeeping_bloc.dart';
import 'correction_request_sheet.dart';

/// Mở bottom sheet chi tiết một ngày công (STT 79.1–79.4).
Future<void> showTimekeepingDayDetailSheet(
  BuildContext context, {
  required DateTime date,
  required MyTimekeepingBloc bloc,
  TimekeepingRecord? record,
  bool canSubmitCorrection = true,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => BlocProvider<MyTimekeepingBloc>.value(
      value: bloc,
      child: _TimekeepingDayDetailSheet(
        date: date,
        record: record,
        canSubmitCorrection: canSubmitCorrection,
        onExplainTap: () async {
          final inferredType = (record != null && record.checkInTime != null && record.checkOutTime == null)
              ? 'MISSING_CHECK_OUT'
              : 'MISSING_CHECK_IN';
          Navigator.of(sheetCtx).pop();
          if (context.mounted) {
            await showCorrectionRequestSheet(
              context,
              bloc: bloc,
              initialDate: date,
              initialAdjustmentType: inferredType,
            );
          }
        },
      ),
    ),
  );
}

enum _DayClassification { noRecord, offOrLeave, incomplete, complete }

class _TimekeepingDayDetailSheet extends StatelessWidget {
  const _TimekeepingDayDetailSheet({
    required this.date,
    required this.record,
    required this.canSubmitCorrection,
    required this.onExplainTap,
  });

  final DateTime date;
  final TimekeepingRecord? record;
  final bool canSubmitCorrection;
  final VoidCallback onExplainTap;

  _DayClassification _classify() {
    final rec = record;
    if (rec == null) {
      return date.weekday == DateTime.sunday ? _DayClassification.offOrLeave : _DayClassification.noRecord;
    }
    final status = rec.status.trim().toLowerCase();
    if (const {'leave', 'off', 'day_off', 'holiday'}.contains(status)) {
      return _DayClassification.offOrLeave;
    }
    final hasDiscrepancy =
        status == 'incomplete' ||
        status == 'absent' ||
        rec.checkInTime == null ||
        rec.checkOutTime == null ||
        (rec.lateMinutes ?? 0) > 0 ||
        (rec.earlyLeaveMinutes ?? 0) > 0;
    return hasDiscrepancy ? _DayClassification.incomplete : _DayClassification.complete;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dateLabel = Formatters.date(date, locale);
    final classification = _classify();
    final rec = record;
    final workdayValue = rec == null
        ? '0'
        : (rec.workday == rec.workday.roundToDouble()
              ? rec.workday.toInt().toString()
              : rec.workday.toStringAsFixed(1));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.rdTkDayDetailTitle(dateLabel), style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            switch (classification) {
              _DayClassification.noRecord => AppNoticeBanner(
                tone: StatusTone.neutral,
                icon: Icons.info_outline_rounded,
                message: l10n.rdTkDayNoRecord,
              ),
              _DayClassification.offOrLeave => AppNoticeBanner(
                tone: StatusTone.info,
                icon: Icons.event_busy_outlined,
                message: l10n.rdTkDayOffOrLeave,
              ),
              _DayClassification.incomplete => AppNoticeBanner(
                tone: StatusTone.warning,
                icon: Icons.warning_amber_rounded,
                message: l10n.rdTkDayIncompleteHint,
              ),
              _DayClassification.complete => const SizedBox.shrink(),
            },
            if (classification != _DayClassification.complete) const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(
                    icon: Icons.login_rounded,
                    label: l10n.timekeepingCheckIn,
                    value: Formatters.time(rec?.checkInTime, locale),
                  ),
                  InfoRow(
                    icon: Icons.logout_rounded,
                    label: l10n.timekeepingCheckOut,
                    value: Formatters.time(rec?.checkOutTime, locale),
                  ),
                  InfoRow(
                    icon: Icons.schedule_rounded,
                    label: l10n.timekeepingShiftsSection,
                    value: rec?.shift != null
                        ? '${rec!.shift!.name} (${rec.shift!.startTime}–${rec.shift!.endTime})'
                        : l10n.commonNotAvailable,
                  ),
                  InfoRow(
                    icon: Icons.work_history_outlined,
                    label: l10n.timekeepingRecordsTab,
                    value: l10n.timekeepingWorkdayValue(workdayValue),
                  ),
                  if (rec != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        if (rec.finalized)
                          AppStatusChip(label: l10n.timekeepingFinalized, tone: StatusTone.info, dense: true),
                        if ((rec.lateMinutes ?? 0) > 0)
                          AppStatusChip(
                            label: l10n.timekeepingLateMinutes(rec.lateMinutes!),
                            tone: StatusTone.warning,
                            icon: Icons.schedule_rounded,
                            dense: true,
                          ),
                        if ((rec.earlyLeaveMinutes ?? 0) > 0)
                          AppStatusChip(
                            label: l10n.timekeepingEarlyMinutes(rec.earlyLeaveMinutes!),
                            tone: StatusTone.warning,
                            icon: Icons.timelapse_rounded,
                            dense: true,
                          ),
                        if ((rec.overtimeMinutes ?? 0) > 0)
                          AppStatusChip(
                            label: l10n.timekeepingOvertimeMinutes(rec.overtimeMinutes!),
                            tone: StatusTone.primary,
                            dense: true,
                          ),
                      ],
                    ),
                    if (rec.note.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(rec.note, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ],
              ),
            ),
            if (canSubmitCorrection) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(label: l10n.rdTkQuickExplainBtn, icon: Icons.edit_calendar_outlined, onPressed: onExplainTap),
            ],
          ],
        ),
      ),
    );
  }
}
