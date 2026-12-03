import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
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
    required this.onSubmit,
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
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bước 1: Gửi mã OTP tới phụ huynh', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          if (students.isEmpty)
            const Text('Hãy tìm học sinh ở mục "Đến cổng" trước khi gửi OTP.')
          else ...[
            DropdownButtonFormField<String>(
              initialValue: students.any((s) => s.id == selectedStudentId) ? selectedStudentId : students.first.id,
              decoration: const InputDecoration(labelText: 'Chọn học sinh *'),
              items: [
                for (final s in students) DropdownMenuItem(value: s.id, child: Text('${s.fullName} (${s.className})')),
              ],
              onChanged: (v) {
                if (v != null) onSelectStudent(v);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Họ tên người đón hộ *', controller: nameCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Số điện thoại người đón *', controller: phoneCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Quan hệ với bé', controller: relationCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: '4 số cuối CCCD (tùy chọn)',
              controller: idLast4Ctrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: 'Biển số xe (tùy chọn)',
              controller: plateCtrl,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Gửi OTP tới phụ huynh',
              icon: Icons.sms_outlined,
              loading: busy,
              onPressed: busy ? null : onSubmit,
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
    required this.onVerify,
    required this.onReset,
  });

  final GuardPickupOtpChallenge challenge;
  final TextEditingController otpCtrl;
  final bool busy;
  final VoidCallback onVerify;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('Bước 2: Nhập mã OTP từ phụ huynh', style: theme.textTheme.titleSmall),
            trailing: const AppStatusChip(label: 'Đang chờ OTP', tone: StatusTone.warning, dense: true),
          ),
          const SizedBox(height: 6),
          Text(
            'SĐT người đón: ***${challenge.phoneLast4}'
            '${challenge.expiresAt == null ? '' : ' · Hết hạn lúc ${Formatters.time(challenge.expiresAt)}'}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'Mã OTP 6 chữ số *',
            controller: otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Xác thực OTP',
            icon: Icons.lock_open_rounded,
            loading: busy,
            onPressed: busy ? null : onVerify,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(label: 'Tạo yêu cầu OTP mới', variant: AppButtonVariant.text, onPressed: onReset),
        ],
      ),
    );
  }
}

/// Thẻ lịch đón OTP đã được xác thực — cho phép mở sheet đối chiếu & bàn giao trẻ ngay.
class GuardVerifiedOtpPickupCard extends StatelessWidget {
  const GuardVerifiedOtpPickupCard({super.key, required this.record, required this.bloc, required this.busy});

  final GuardPickupRecord record;
  final GuardGatePickupBloc bloc;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('OTP hợp lệ · Bé ${record.studentName}', style: theme.textTheme.titleSmall),
            subtitle: Text('Người đón hộ: ${record.picker.fullName}', style: theme.textTheme.bodySmall),
            trailing: const AppStatusChip(label: 'Đã xác thực OTP', tone: StatusTone.success, dense: true),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Đối chiếu & xác nhận giao trẻ ngay',
            icon: Icons.verified_user_rounded,
            loading: busy,
            onPressed: busy ? null : () => showGuardConfirmPickupSheet(context, bloc: bloc, record: record),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: 'Hoàn tất / Tạo phiên OTP khác',
            variant: AppButtonVariant.text,
            onPressed: () => bloc.add(const GuardGateOtpReset()),
          ),
        ],
      ),
    );
  }
}
