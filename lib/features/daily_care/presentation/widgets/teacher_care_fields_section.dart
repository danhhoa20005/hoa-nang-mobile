import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../domain/entities/care_entities.dart';
import 'care_allergy_callout.dart';
import 'care_content_card.dart';

/// Thanh tiến độ 4 mục & trạng thái nháp/đã gửi sổ chăm sóc lớp.
class TeacherCareStatusHeader extends StatelessWidget {
  const TeacherCareStatusHeader({
    super.key,
    required this.content,
    required this.notesCount,
    required this.isDirty,
    required this.submitting,
    required this.existingReport,
    required this.onDiscard,
  });

  final CareContent content;
  final int notesCount;
  final bool isDirty;
  final bool submitting;
  final ClassCareReport? existingReport;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filled = CareField.values.where((f) => content.valueOf(f).trim().isNotEmpty).length;
    final rem = CareField.values.length - filled;
    final existing = existingReport;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: l10n.dailyCareTeacherProgressTitle,
          summaryText: l10n.dailyCareTeacherProgressSummary(filled, notesCount),
          segments: [
            LucianMeterSegment(
              label: l10n.commonRecordedShort,
              value: filled.toDouble(),
              valueText: '$filled',
              color: context.semantic.success,
            ),
            LucianMeterSegment(
              label: l10n.commonNotRecordedShort,
              value: rem.toDouble(),
              valueText: '$rem',
              color: Theme.of(context).colorScheme.outlineVariant,
              isRemainder: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LucianInlineAlert(
          tone: isDirty ? LucianAlertTone.warning : (existing != null ? LucianAlertTone.success : LucianAlertTone.info),
          icon: isDirty ? Icons.edit_outlined : Icons.medical_information_outlined,
          title: isDirty
              ? l10n.dailyCareUnsaved
              : existing != null
              ? l10n.dailyCareSentInfo(Formatters.time(existing.sentAt), existing.recordedByName)
              : l10n.dailyCareNotSentYet,
          message: l10n.dailyCareAllergyReminderMessage,
          action: isDirty
              ? TextButton(
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: submitting ? null : onDiscard,
                  child: Text(l10n.dailyCareDiscardChanges),
                )
              : null,
        ),
      ],
    );
  }
}

/// Khối 4 mục nhập nội dung chung (Hoạt động, Bữa ăn + cảnh báo dị ứng, Giấc ngủ + chọn giờ ngủ, Sức khỏe).
class TeacherCareFieldsSection extends StatelessWidget {
  const TeacherCareFieldsSection({
    super.key,
    required this.controllers,
    required this.submitting,
    required this.dietaryAlerts,
    required this.dietaryAlertsFailure,
    required this.onRetryAlerts,
    required this.onFieldChanged,
    required this.onPickSleepTime,
  });

  final Map<CareField, TextEditingController> controllers;
  final bool submitting;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;
  final VoidCallback onRetryAlerts;
  final void Function(CareField field, String value) onFieldChanged;
  final VoidCallback onPickSleepTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.dailyCareCommonSection, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final f in CareField.values) ...[
          if (f == CareField.meals && (dietaryAlerts != null || dietaryAlertsFailure != null)) ...[
            CareAllergyCallout(alerts: dietaryAlerts, failure: dietaryAlertsFailure, onRetry: onRetryAlerts),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (f == CareField.sleep)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Align(
                alignment: Alignment.centerRight,
                child: ActionChip(
                  avatar: Icon(Icons.schedule_rounded, size: 18, color: theme.colorScheme.primary),
                  label: Text(l10n.dailyCareSleepPickAction),
                  onPressed: submitting ? null : onPickSleepTime,
                ),
              ),
            ),
          AppTextField(
            label: careFieldMeta(l10n, f).$2,
            hint: l10n.dailyCareFieldHint,
            controller: controllers[f],
            prefixIcon: careFieldMeta(l10n, f).$1,
            maxLines: 3,
            maxLength: kCareFieldMaxLength,
            enabled: !submitting,
            onChanged: (v) => onFieldChanged(f, v),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}
