import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import 'guard_incident_sheet.dart';

/// **G11 — Trường hợp cần xác minh**: tổng hợp các lịch đón cần OTP, đối chiếu ảnh,
/// đối chiếu biển số, bé đang vắng mặt và các sự cố `invalid_picker`/`unauthorized_person`.
///
/// SECURITY: Tuyệt đối KHÔNG cung cấp nút xác nhận bàn giao nhanh hay bỏ qua xác minh.
Future<void> showGuardVerificationQueueSheet(
  BuildContext context, {
  required List<GuardPickupRecord> verificationPickups,
  required List<GuardIncident> verificationIncidents,
  required VoidCallback onOpenGate,
  ValueChanged<GuardIncident>? onOpenIncident,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _VerificationQueueBody(
      pickups: verificationPickups,
      incidents: verificationIncidents,
      onOpenGate: () {
        Navigator.of(sheetCtx).pop();
        onOpenGate();
      },
      onOpenIncident: onOpenIncident == null
          ? null
          : (inc) {
              Navigator.of(sheetCtx).pop();
              onOpenIncident(inc);
            },
    ),
  );
}

class _VerificationQueueBody extends StatelessWidget {
  const _VerificationQueueBody({
    required this.pickups,
    required this.incidents,
    required this.onOpenGate,
    this.onOpenIncident,
  });

  final List<GuardPickupRecord> pickups;
  final List<GuardIncident> incidents;
  final VoidCallback onOpenGate;
  final ValueChanged<GuardIncident>? onOpenIncident;

  List<String> _pickupReasons(GuardPickupRecord rec) => [
    if (rec.isOtp) 'Đón hộ qua mã OTP',
    if (rec.picker.requiresPhotoComparison) 'Cần đối chiếu ảnh chân dung',
    if (rec.picker.requiresVehicleComparison) 'Cần đối chiếu biển số ${rec.picker.vehiclePlate}',
    if (rec.isStudentAbsent) 'Bé đang điểm danh vắng mặt',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = pickups.length + incidents.length;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCardHeader(
            title: Text('Trường hợp cần xác minh', style: theme.textTheme.titleLarge),
            trailing: AppStatusChip(
              label: '$total trường hợp',
              tone: total > 0 ? StatusTone.warning : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const AppNoticeBanner(
            tone: StatusTone.warning,
            icon: Icons.gpp_maybe_outlined,
            title: 'Không bỏ qua quy trình xác minh',
            message:
                'Mọi trường hợp dưới đây cần đối chiếu kỹ tại Cổng đón trẻ hoặc liên hệ trực tiếp Ban Giám hiệu khi có sai khác.',
          ),
          if (total == 0) ...[
            const SizedBox(height: AppSpacing.md),
            const AppEmptyState(
              icon: Icons.verified_user_outlined,
              title: 'Không có trường hợp cần xác minh đặc biệt',
              message: 'Các lượt đón và an ninh cổng hiện đang ổn định.',
            ),
          ] else ...[
            if (incidents.isNotEmpty) ...[
              AppSectionHeader(title: 'Cảnh báo an ninh cổng (${incidents.length})', topPadding: AppSpacing.md),
              for (final inc in incidents) ...[
                _VerificationIncidentItem(
                  incident: inc,
                  onTap: onOpenIncident == null ? null : () => onOpenIncident!(inc),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            if (pickups.isNotEmpty) ...[
              AppSectionHeader(title: 'Lịch đón cần đối chiếu kỹ (${pickups.length})', topPadding: AppSpacing.md),
              for (final rec in pickups) ...[
                _VerificationPickupItem(record: rec, reasons: _pickupReasons(rec), onOpenGate: onOpenGate),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _VerificationPickupItem extends StatelessWidget {
  const _VerificationPickupItem({required this.record, required this.reasons, required this.onOpenGate});

  final GuardPickupRecord record;
  final List<String> reasons;
  final VoidCallback onOpenGate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (record.className.isNotEmpty) record.className,
                if (record.picker.fullName.isNotEmpty) 'Người đón: ${record.picker.fullName}',
                if (record.expectedPickupTime.isNotEmpty) record.expectedPickupTime,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: record.isOtp ? 'OTP' : 'Đối chiếu',
              tone: record.isStudentAbsent ? StatusTone.danger : StatusTone.warning,
              dense: true,
            ),
          ),
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: 4,
              children: [
                for (final reason in reasons)
                  AppStatusChip(label: reason, tone: StatusTone.warning, icon: Icons.rule_rounded, dense: true),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Mở cổng đón trẻ để xác minh',
            icon: Icons.qr_code_scanner_rounded,
            variant: AppButtonVariant.outlined,
            onPressed: onOpenGate,
          ),
        ],
      ),
    );
  }
}

class _VerificationIncidentItem extends StatelessWidget {
  const _VerificationIncidentItem({required this.incident, this.onTap});

  final GuardIncident incident;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryLabel = guardIncidentCategories[incident.category] ?? incident.category;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('$categoryLabel · ${incident.location}', style: theme.textTheme.titleSmall),
            subtitle: Text(
              incident.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
            trailing: const AppStatusChip(label: 'Cảnh báo', tone: StatusTone.danger, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Giữ trẻ an toàn tại khu vực cổng và liên hệ ngay Ban Giám hiệu để xác minh.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w600),
          ),
          if (onTap != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Xem chi tiết sự cố',
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: onTap,
            ),
          ],
        ],
      ),
    );
  }
}
