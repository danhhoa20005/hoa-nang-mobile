import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_logs_entities.dart';
import 'guard_incident_sheet.dart';

/// **G08 — Chi tiết sự cố an ninh**: mở khi chạm bất kỳ thẻ sự cố nào từ **G07** hoặc **G01**.
///
/// SECURITY:
/// - Chỉ hiển thị tên học sinh liên quan tối giản (`studentName`, không mở hồ sơ đầy đủ).
/// - Chỉ cho phép chuyển sang `in_progress` / `handed_over`, TUYỆT ĐỐI KHÔNG có nút `closed`.
Future<void> showGuardIncidentDetailSheet(
  BuildContext context, {
  required GuardIncident incident,
  bool busy = false,
  void Function(GuardIncidentUpdateStatus nextStatus, String resolutionNote)? onUpdateStatus,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _GuardIncidentDetailBody(incident: incident, busy: busy, onUpdateStatus: onUpdateStatus),
  );
}

class _GuardIncidentDetailBody extends StatelessWidget {
  const _GuardIncidentDetailBody({required this.incident, required this.busy, this.onUpdateStatus});

  final GuardIncident incident;
  final bool busy;
  final void Function(GuardIncidentUpdateStatus nextStatus, String resolutionNote)? onUpdateStatus;

  (String, StatusTone) get _statusMeta => switch (incident.status) {
    'open' => ('Mới ghi nhận', StatusTone.warning),
    'in_progress' => ('Đang xử lý', StatusTone.info),
    'handed_over' => ('Đã bàn giao', StatusTone.primary),
    'closed' => ('Đã đóng', StatusTone.success),
    _ => (incident.status, StatusTone.neutral),
  };

  (String, StatusTone) get _severityMeta => switch (incident.severity) {
    'emergency' => ('Khẩn cấp', StatusTone.danger),
    'serious' => ('Nghiêm trọng', StatusTone.warning),
    _ => ('Bình thường', StatusTone.neutral),
  };

  String _roleLabel(String role) => switch (role.toLowerCase().trim()) {
    'principal' => 'Ban Giám hiệu',
    'vice_principal' => 'Phó Hiệu trưởng',
    'admin' => 'Quản trị trường',
    'guard' || 'security' => 'Bảo vệ',
    'teacher' => 'Giáo viên',
    'hr' => 'Nhân sự',
    'chef' || 'kitchen' => 'Bếp / Dinh dưỡng',
    'accountant' => 'Kế toán',
    'nurse' => 'Y tế',
    'system' => 'Hệ thống',
    _ => role,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryLabel = guardIncidentCategories[incident.category] ?? incident.category;
    final (statusLabel, statusTone) = _statusMeta;
    final (sevLabel, sevTone) = _severityMeta;
    final sortedNotes = [...incident.managementNotes]
      ..sort((a, b) => (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)));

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
            title: Text(categoryLabel, style: theme.textTheme.titleLarge),
            subtitle: Text(
              '${incident.location} · ${Formatters.dateKeyDisplay(incident.incidentDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              AppStatusChip(label: sevLabel, tone: sevTone, dense: true),
              if (incident.studentName.isNotEmpty)
                AppStatusChip(
                  label: 'Liên quan: ${incident.studentName}',
                  tone: StatusTone.info,
                  icon: Icons.child_care_rounded,
                  dense: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mô tả sự việc', style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(incident.description, style: theme.textTheme.bodyMedium),
                if (incident.actionTaken.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text('Biện pháp xử lý ban đầu', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(incident.actionTaken, style: theme.textTheme.bodySmall),
                ],
                if (incident.resolutionNote.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text('Ghi chú cập nhật', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(incident.resolutionNote, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const AppSectionHeader(title: 'Dòng thời gian xử lý', topPadding: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TimelineStep(
                  title: 'Báo cáo sự cố',
                  actor: incident.reportedByName.isEmpty ? 'Tổ bảo vệ' : incident.reportedByName,
                  timestamp: incident.effectiveReportedAt,
                  tone: StatusTone.warning,
                ),
                if (incident.acknowledgedAt != null || incident.acknowledgedByName.isNotEmpty) ...[
                  const Divider(height: AppSpacing.md),
                  _TimelineStep(
                    title: 'Ban Giám hiệu tiếp nhận',
                    actor: incident.acknowledgedByName.isEmpty ? 'Quản lý trường' : incident.acknowledgedByName,
                    timestamp: incident.acknowledgedAt,
                    tone: StatusTone.info,
                  ),
                ],
                for (final note in sortedNotes) ...[
                  const Divider(height: AppSpacing.md),
                  _TimelineStep(
                    title: 'Chỉ đạo quản lý',
                    actor: [note.authorName, if (note.authorRole.isNotEmpty) _roleLabel(note.authorRole)].join(' · '),
                    timestamp: note.createdAt,
                    body: note.note,
                    tone: StatusTone.primary,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (incident.canGuardUpdate && onUpdateStatus != null)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (incident.isOpen)
                  AppButton(
                    label: 'Đang xử lý',
                    icon: Icons.play_arrow_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: busy,
                    onPressed: busy ? null : () => _promptAndUpdate(context, GuardIncidentUpdateStatus.inProgress),
                  ),
                AppButton(
                  label: 'Bàn giao quản lý',
                  icon: Icons.forward_to_inbox_rounded,
                  variant: AppButtonVariant.primary,
                  expand: false,
                  loading: busy,
                  onPressed: busy ? null : () => _promptAndUpdate(context, GuardIncidentUpdateStatus.handedOver),
                ),
              ],
            )
          else
            Text(
              incident.isHandedOver
                  ? 'Sự cố đã bàn giao cho Ban Giám hiệu xử lý — không thể chỉnh sửa.'
                  : incident.isClosed
                  ? 'Sự cố đã được đóng bởi Ban Giám hiệu.'
                  : 'Chế độ xem chi tiết chỉ đọc.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }

  Future<void> _promptAndUpdate(BuildContext context, GuardIncidentUpdateStatus nextStatus) async {
    final note = await showAppReasonDialog(
      context,
      title: 'Cập nhật: ${nextStatus.label}',
      label: 'Ghi chú xử lý (tùy chọn)',
      confirmLabel: 'Cập nhật',
      required: false,
    );
    if (note == null || !context.mounted) return;
    Navigator.of(context).pop();
    onUpdateStatus?.call(nextStatus, note);
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.actor,
    required this.timestamp,
    required this.tone,
    this.body,
  });

  final String title;
  final String actor;
  final DateTime? timestamp;
  final StatusTone tone;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (_, fg) = AppStatusChip.toneColors(context, tone);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                [if (actor.isNotEmpty) actor, if (timestamp != null) Formatters.dateTime(timestamp)].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (body != null && body!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(body!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
