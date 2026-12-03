import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/entities/hr_guards.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem chi tiết bản công nhân viên trong ngày (`HR05` — CHỈ XEM cho HR).
///
/// SECURITY: HR không chỉnh sửa trực tiếp giờ chấm công trên màn này; mọi bổ sung
/// phải đi qua đơn điều chỉnh công do Hiệu trưởng phê duyệt.
Future<void> showHrTimekeepingDetailSheet(
  BuildContext context, {
  required DailyTimekeepingRow row,
  required String dateKey,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrTimekeepingDetailSheet(row: row, dateKey: dateKey),
  );
}

class _HrTimekeepingDetailSheet extends StatelessWidget {
  const _HrTimekeepingDetailSheet({required this.row, required this.dateKey});

  final DailyTimekeepingRow row;
  final String dateKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = _rowStatus(row);
    final shiftText = row.shiftName != null
        ? '${row.shiftName} (${row.shiftStart ?? '—'}–${row.shiftEnd ?? '—'})'
        : (row.scheduledStartTime != null ? 'Giờ vào chuẩn ${row.scheduledStartTime}' : 'Chưa gán ca trực');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(row.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${row.employeeCode} · ${HrHierarchyGuard.roleLabel(row.role)} · ${Formatters.dateKeyDisplay(dateKey)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(
                label: row.finalized ? 'Đã chốt công' : 'Chưa chốt công',
                tone: row.finalized ? StatusTone.success : StatusTone.neutral,
                dense: true,
              ),
              if (row.source.isNotEmpty)
                AppStatusChip(
                  label: 'Nguồn: ${HrStatusDisplay.timekeepingSourceLabel(row.source)}',
                  tone: StatusTone.info,
                  dense: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chi tiết ca & lượt chấm',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(icon: Icons.schedule_outlined, label: 'Ca làm việc', value: shiftText),
                if (row.scheduledStartTime != null && row.scheduledStartTime!.isNotEmpty)
                  HrInfoLine(icon: Icons.alarm_outlined, label: 'Giờ vào chuẩn', value: row.scheduledStartTime!),
                HrInfoLine(
                  icon: Icons.login_rounded,
                  label: 'Giờ vào',
                  value:
                      '${Formatters.time(row.checkInTime)}'
                      '${row.checkInSource.isNotEmpty ? ' · ${HrStatusDisplay.timekeepingSourceLabel(row.checkInSource)}' : ''}',
                ),
                HrInfoLine(
                  icon: Icons.logout_rounded,
                  label: 'Giờ ra',
                  value:
                      '${Formatters.time(row.checkOutTime)}'
                      '${row.checkOutSource.isNotEmpty ? ' · ${HrStatusDisplay.timekeepingSourceLabel(row.checkOutSource)}' : ''}',
                ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  icon: Icons.timelapse_rounded,
                  label: 'Tổng thời gian',
                  value: HrStatusDisplay.minutesLabel(row.workingMinutes),
                ),
                HrInfoLine(
                  icon: Icons.running_with_errors_rounded,
                  label: 'Đi muộn',
                  value: (row.lateMinutes ?? 0) > 0 ? '${row.lateMinutes} phút' : 'Không',
                ),
                HrInfoLine(
                  icon: Icons.directions_walk_rounded,
                  label: 'Về sớm',
                  value: (row.earlyLeaveMinutes ?? 0) > 0 ? '${row.earlyLeaveMinutes} phút' : 'Không',
                ),
                HrInfoLine(
                  icon: Icons.more_time_rounded,
                  label: 'Tăng ca',
                  value: (row.overtimeMinutes ?? 0) > 0 ? '${row.overtimeMinutes} phút' : 'Không',
                ),
                if (row.note.isNotEmpty) ...[
                  const Divider(height: AppSpacing.md),
                  HrInfoLine(icon: Icons.notes_rounded, label: 'Ghi chú', value: row.note),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.lock_outline_rounded,
            title: 'Bản công chỉ xem đối với HR',
            message:
                'HR không chỉnh sửa trực tiếp giờ chấm công. Nhân sự cần gửi đơn bổ sung công để Hiệu trưởng duyệt.',
          ),
        ],
      ),
    );
  }

  static (String, StatusTone) _rowStatus(DailyTimekeepingRow row) {
    if (row.hasNoPunch) return ('Chưa chấm', StatusTone.neutral);
    if (row.missing) return ('Thiếu lượt', StatusTone.warning);
    if (row.isLate) return ('Đi muộn', StatusTone.warning);
    return (row.finalized ? 'Đã chốt' : 'Đủ lượt', StatusTone.success);
  }
}
