import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_safety_bloc.dart';
import 'guard_safety_sheets.dart';

/// Phân đoạn 1 của Tab 4: Sự cố an ninh (`GET/POST /guard/incidents`, `PATCH /guard/incidents/:id`).
///
/// SECURITY (`guardController.js:526-532`):
/// - CHỈ hiển thị nút chuyển sang `in_progress` hoặc `handed_over` — TUYỆT ĐỐI KHÔNG có `'closed'`.
/// - Khi sự cố đã `handed_over` hoặc `closed`, vô hiệu hóa hoàn toàn chỉnh sửa.
class GuardIncidentsTab extends StatelessWidget {
  const GuardIncidentsTab({super.key, required this.state});

  final GuardSafetyState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardSafetyBloc>();
    final sem = context.semantic;
    final openCount = state.incidents.where((i) => i.isOpen || i.status == 'in_progress').length;
    final handedOverCount = state.incidents.where((i) => i.isHandedOver).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: 'Tổng sự cố',
              value: '${state.incidents.length}',
              accentColor: Theme.of(context).colorScheme.primary,
            ),
            HnStatItem(label: 'Đang mở', value: '$openCount', accentColor: openCount > 0 ? sem.danger : sem.success),
            HnStatItem(label: 'Đã bàn giao', value: '$handedOverCount', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'Báo cáo sự cố mới',
          icon: Icons.add_alert_rounded,
          loading: state.isSubmitting,
          onPressed: state.isSubmitting ? null : () => showGuardCreateIncidentSheet(context, bloc: bloc),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.incidents.isEmpty)
          const AppCard(child: Text('Chưa ghi nhận sự cố an ninh nào.'))
        else
          for (final incident in state.incidents) ...[
            _IncidentCard(incident: incident, busy: state.isSubmitting, bloc: bloc),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _IncidentCard extends StatelessWidget {
  const _IncidentCard({required this.incident, required this.busy, required this.bloc});

  final GuardIncident incident;
  final bool busy;
  final GuardSafetyBloc bloc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryLabel = guardIncidentCategories[incident.category] ?? incident.category;
    final (statusLabel, statusTone) = switch (incident.status) {
      'open' => ('Mới ghi nhận', StatusTone.warning),
      'in_progress' => ('Đang xử lý', StatusTone.info),
      'handed_over' => ('Đã bàn giao', StatusTone.primary),
      'closed' => ('Đã đóng', StatusTone.success),
      _ => (incident.status, StatusTone.neutral),
    };
    final (sevLabel, sevTone) = switch (incident.severity) {
      'emergency' => ('Khẩn cấp', StatusTone.danger),
      'serious' => ('Nghiêm trọng', StatusTone.warning),
      _ => ('Thông thường', StatusTone.neutral),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('$categoryLabel · ${incident.location}', style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (incident.occurredAt != null) Formatters.dateTime(incident.occurredAt),
                if (incident.reportedByName.isNotEmpty) incident.reportedByName,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: 6),
          AppStatusChip(label: sevLabel, tone: sevTone, dense: true),
          const SizedBox(height: 6),
          Text(incident.description, style: theme.textTheme.bodyMedium),
          if (incident.actionTaken.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Xử lý ban đầu: ${incident.actionTaken}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (incident.resolutionNote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Ghi chú cập nhật: ${incident.resolutionNote}', style: theme.textTheme.bodySmall),
          ],
          if (incident.managementNotes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: context.semantic.infoContainer.withValues(alpha: 0.55),
                borderRadius: AppRadius.input,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chỉ đạo từ Ban Giám hiệu:',
                    style: theme.textTheme.labelMedium?.copyWith(color: context.semantic.info),
                  ),
                  for (final m in incident.managementNotes)
                    Text('• ${m.authorName}: ${m.note}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (incident.canGuardUpdate)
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
                  variant: AppButtonVariant.tonal,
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
                  : 'Sự cố đã được đóng bởi Ban Giám hiệu.',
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
    bloc.add(
      GuardIncidentStatusUpdated(
        incidentId: incident.id,
        currentStatus: incident.status,
        nextStatus: nextStatus,
        resolutionNote: note,
      ),
    );
  }
}
