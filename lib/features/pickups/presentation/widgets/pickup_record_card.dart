import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/pickup_entities.dart';

/// Quy đổi mã lỗi cục bộ của phân hệ đón trả trẻ sang thông điệp bản địa hóa.
String pickupFailureMessage(AppLocalizations l10n, Failure failure) {
  if (failure is ValidationFailure) {
    return switch (failure.code) {
      'PICKUP_PICKER_REQUIRED' => l10n.pickupsErrorPickerRequired,
      'PICKUP_PAST_DATE' => l10n.pickupsErrorPastDate,
      'PICKUP_INVALID_TIME' => l10n.pickupsErrorInvalidTime,
      'PICKUP_NOTE_TOO_LONG' => l10n.pickupsErrorNoteTooLong,
      'PICKUP_IDENTITY_REQUIRED' => l10n.pickupsErrorIdentityRequired,
      'PICKUP_UNDO_REASON_REQUIRED' => l10n.pickupsErrorUndoReasonRequired,
      'PICKUP_OTP_NAME_REQUIRED' => l10n.pickupsOtpErrorName,
      'PICKUP_OTP_PHONE_INVALID' => l10n.pickupsOtpErrorPhone,
      'PICKUP_OTP_ID_LAST4_INVALID' => l10n.pickupsOtpErrorIdLast4,
      'PICKUP_OTP_CODE_INVALID' => l10n.pickupsOtpErrorCode,
      'PICKUP_OTP_EXPIRED' => l10n.pickupsOtpExpired,
      _ => failureMessage(l10n, failure),
    };
  }
  return failureMessage(l10n, failure);
}

/// Thẻ hiển thị một lịch đón trẻ trên màn phụ huynh.
///
/// SECURITY: TUYỆT ĐỐI không hiển thị QR, OTP hay `pickupCode`.
class PickupRecordCard extends StatelessWidget {
  const PickupRecordCard({super.key, required this.record, this.cancelling = false, this.onCancel});

  final PickupRecord record;
  final bool cancelling;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final date = SchoolTime.parseDateKey(record.pickupDate);
    final status = StatusPresentation.request(context, record.status);
    final pickerTitle = [
      record.picker.fullName,
      if (record.picker.relationship.isNotEmpty) '(${record.picker.relationship})',
    ].join(' ');
    final dateTimeLabel = [
      Formatters.date(date),
      if (record.expectedPickupTime.isNotEmpty) record.expectedPickupTime,
    ].join(' · ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pickerTitle.isEmpty ? l10n.commonNotAvailable : pickerTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              status.chip(dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          InfoRow(icon: Icons.event_outlined, label: l10n.pickupsDateLabel, value: dateTimeLabel),
          if (record.picker.phone.isNotEmpty)
            InfoRow(icon: Icons.phone_outlined, label: l10n.pickupsPickerLabel, value: record.picker.phone),
          if (record.note.trim().isNotEmpty)
            InfoRow(icon: Icons.notes_outlined, label: l10n.commonNote, value: record.note.trim()),
          if (record.confirmedByName.isNotEmpty)
            InfoRow(icon: Icons.verified_user_outlined, label: l10n.pickupsConfirmedBy, value: record.confirmedByName),
          if (record.confirmedAt != null)
            InfoRow(
              icon: Icons.schedule_outlined,
              label: l10n.pickupsConfirmedAt,
              value: Formatters.dateTime(record.confirmedAt),
            ),
          if (record.cancellationReason.trim().isNotEmpty)
            InfoRow(
              icon: Icons.cancel_outlined,
              label: l10n.pickupsCancellationReason,
              value: record.cancellationReason.trim(),
            ),
          if (record.isScheduled && onCancel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.pickupsCancelAction,
              icon: Icons.cancel_outlined,
              variant: AppButtonVariant.outlined,
              loading: cancelling,
              onPressed: onCancel,
            ),
          ],
        ],
      ),
    );
  }
}
