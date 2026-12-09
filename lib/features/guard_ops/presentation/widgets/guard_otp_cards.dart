import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_pickup_sheets.dart';

/// Thẻ bước 1: nhập thông tin người đón hộ và gửi OTP tới phụ huynh (`POST /pickups/pickup-otp`).
class GuardOtpRequestCard extends StatelessWidget {
  const GuardOtpRequestCard({
    super.key,
    required this.students,
    required this.selectedStudentId,
    required this.onSelectStudent,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.relationCtrl,
    required this.idLast4Ctrl,
    required this.plateCtrl,
    required this.busy,
    this.readOnly = false,
    required this.onSubmit,
    this.nameError,
    this.phoneError,
    this.onFieldChanged,
  });

  final List<GuardStudentSummary> students;
  final String selectedStudentId;
  final ValueChanged<String> onSelectStudent;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController relationCtrl;
  final TextEditingController idLast4Ctrl;
  final TextEditingController plateCtrl;
  final bool busy;
  final bool readOnly;
  final VoidCallback onSubmit;
  final String? nameError;
  final String? phoneError;
  final VoidCallback? onFieldChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.guardOtpStep1Title, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          if (students.isEmpty)
            Text(l10n.guardOtpNoStudentsHint)
          else ...[
            DropdownButtonFormField<String>(
              initialValue: students.any((s) => s.id == selectedStudentId) ? selectedStudentId : students.first.id,
              decoration: InputDecoration(labelText: l10n.guardSelectStudentField),
              items: [
                for (final s in students) DropdownMenuItem(value: s.id, child: Text('${s.fullName} (${s.className})')),
              ],
              onChanged: (v) {
                if (v != null) onSelectStudent(v);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.guardOtpProxyNameField,
              controller: nameCtrl,
              errorText: nameError,
              onChanged: onFieldChanged == null ? null : (_) => onFieldChanged!(),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.guardOtpProxyPhoneField,
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              errorText: phoneError,
              onChanged: onFieldChanged == null ? null : (_) => onFieldChanged!(),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.guardPickerRelationField, controller: relationCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.guardOtpIdLast4Field,
              controller: idLast4Ctrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.guardOtpPlateField,
              controller: plateCtrl,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.guardOtpSendBtn,
              icon: Icons.sms_outlined,
              loading: busy,
              onPressed: busy || readOnly ? null : onSubmit,
            ),
          ],
        ],
      ),
    );
  }
}

/// Thẻ bước 2: nhập mã OTP 6 chữ số để xác thực (`POST /pickups/pickup-otp/:id/verify`).
class GuardOtpVerifyCard extends StatelessWidget {
  const GuardOtpVerifyCard({
    super.key,
    required this.challenge,
    required this.otpCtrl,
    required this.busy,
    this.readOnly = false,
    required this.onVerify,
    required this.onReset,
    this.errorText,
    this.onChanged,
  });

  final GuardPickupOtpChallenge challenge;
  final TextEditingController otpCtrl;
  final bool busy;
  final bool readOnly;
  final VoidCallback onVerify;
  final VoidCallback onReset;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.guardOtpStep2Title, style: theme.textTheme.titleSmall),
            trailing: AppStatusChip(label: l10n.guardOtpWaitingChip, tone: StatusTone.warning, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${l10n.guardOtpPickerPhoneLine(challenge.phoneLast4)}'
            '${challenge.expiresAt == null ? '' : l10n.guardOtpExpiresAtSuffix(Formatters.time(challenge.expiresAt))}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l10n.guardOtpSixDigitsField,
            controller: otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            errorText: errorText,
            onChanged: onChanged,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardOtpVerifyBtn,
            icon: Icons.lock_open_rounded,
            loading: busy,
            onPressed: busy || readOnly ? null : onVerify,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.guardOtpNewRequestBtn,
            variant: AppButtonVariant.text,
            onPressed: busy || readOnly ? null : onReset,
          ),
        ],
      ),
    );
  }
}

/// Thẻ lịch đón OTP đã được xác thực — cho phép mở sheet đối chiếu & bàn giao trẻ ngay.
class GuardVerifiedOtpPickupCard extends StatelessWidget {
  const GuardVerifiedOtpPickupCard({
    super.key,
    required this.record,
    required this.bloc,
    required this.busy,
    this.readOnly = false,
  });

  final GuardPickupRecord record;
  final GuardGatePickupBloc bloc;
  final bool busy;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.guardOtpValidCardTitle(record.studentName), style: theme.textTheme.titleSmall),
            subtitle: Text(l10n.guardOtpProxyPickerLine(record.picker.fullName), style: theme.textTheme.bodySmall),
            trailing: AppStatusChip(label: l10n.guardOtpVerifiedChip, tone: StatusTone.success, dense: true),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardOtpConfirmNowBtn,
            icon: Icons.verified_user_rounded,
            loading: busy,
            onPressed: busy || readOnly ? null : () => showGuardConfirmPickupSheet(context, bloc: bloc, record: record),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.guardOtpResetBtn,
            variant: AppButtonVariant.text,
            onPressed: busy || readOnly ? null : () => bloc.add(const GuardGateOtpReset()),
          ),
        ],
      ),
    );
  }
}
