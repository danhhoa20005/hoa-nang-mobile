import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_pickup_detail_sheet.dart';

/// Thẻ lịch đón đăng ký trước trong **G02** — chạm để mở **G03** trước khi vào **G04**.
class GuardScheduledPickupCard extends StatelessWidget {
  const GuardScheduledPickupCard({super.key, required this.record, required this.busy, required this.onOpenDetail});

  final GuardPickupRecord record;
  final bool busy;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: busy ? null : onOpenDetail,
      semanticLabel: 'Chi tiết lịch đón bé ${record.studentName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              'Người đón: ${record.picker.fullName}'
              '${record.picker.relationship.isEmpty ? '' : ' (${record.picker.relationship})'}',
              style: theme.textTheme.bodySmall,
            ),
            trailing: AppStatusChip(
              label: record.expectedPickupTime.isNotEmpty ? record.expectedPickupTime : 'Chờ giao',
              tone: record.isOtp ? StatusTone.warning : StatusTone.info,
              dense: true,
            ),
          ),
          if (record.picker.vehiclePlate.isNotEmpty || record.picker.identityCardLast4.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (record.picker.identityCardLast4.isNotEmpty) 'CCCD: ****${record.picker.identityCardLast4}',
                if (record.picker.vehiclePlate.isNotEmpty) 'Biển số: ${record.picker.vehiclePlate}',
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Xem chi tiết & đối chiếu',
            icon: Icons.verified_user_outlined,
            loading: busy,
            onPressed: busy ? null : onOpenDetail,
          ),
        ],
      ),
    );
  }
}

/// Thẻ học sinh trong danh sách lớp **G02** — chạm để mở **G03 Chi tiết đón trẻ** trước khi sang **G04**.
class GuardRosterStudentCard extends StatelessWidget {
  const GuardRosterStudentCard({super.key, required this.item, required this.busy, required this.bloc});

  final GuardPickupRosterItem item;
  final bool busy;
  final GuardGatePickupBloc bloc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusChip = item.departed
        ? const AppStatusChip(label: 'Đã bàn giao', tone: StatusTone.success, dense: true)
        : item.hasScheduledPickup
        ? const AppStatusChip(label: 'Đã đăng ký', tone: StatusTone.info, dense: true)
        : item.isAbsent
        ? const AppStatusChip(label: 'Vắng mặt', tone: StatusTone.neutral, dense: true)
        : const AppStatusChip(label: 'Chờ đón', tone: StatusTone.warning, dense: true);

    void openDetail() => showGuardPickupDetailSheet(context, bloc: bloc, item: item, busy: busy);

    return AppCard(
      onTap: openDetail,
      semanticLabel: 'Chi tiết đón trẻ bé ${item.fullName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(item.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              item.studentCode.isEmpty ? item.className : '${item.studentCode} · ${item.className}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: statusChip,
          ),
          if (item.departed) ...[
            const SizedBox(height: 6),
            Text(
              'Đã giao cho ${item.departedPickerName.isEmpty ? 'phụ huynh' : item.departedPickerName}'
              '${item.departedAt == null ? '' : ' lúc ${Formatters.time(item.departedAt)}'}',
              style: theme.textTheme.bodySmall,
            ),
            if (item.canUndo) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Hoàn tác bàn giao',
                icon: Icons.undo_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        final reason = await showAppReasonDialog(
                          context,
                          title: 'Hoàn tác bàn giao trẻ',
                          label: 'Lý do hoàn tác *',
                          message: 'Hệ thống sẽ gửi thông báo đính chính tới phụ huynh của bé ${item.fullName}.',
                          confirmLabel: 'Hoàn tác',
                          required: true,
                        );
                        if (reason != null && reason.trim().isNotEmpty && context.mounted) {
                          bloc.add(GuardGateUndoHandoverSubmitted(pickupId: item.confirmedPickupId!, reason: reason));
                        }
                      },
              ),
            ],
          ] else ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: item.hasScheduledPickup ? 'Xem chi tiết & xác nhận giao trẻ' : 'Xem chi tiết & bàn giao',
              icon: Icons.verified_user_outlined,
              variant: item.hasScheduledPickup ? AppButtonVariant.primary : AppButtonVariant.outlined,
              loading: busy,
              onPressed: busy ? null : openDetail,
            ),
          ],
        ],
      ),
    );
  }
}
