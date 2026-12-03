import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_safety_bloc.dart';
import 'guard_safety_sheets.dart';

/// Phân đoạn 1 của Tab 4 (**G07** + **G08** + **G09**): Sự cố an ninh sắp xếp theo mức độ
/// (`emergency` → `serious` → `normal`, mới nhất trước), lọc mức độ/trạng thái và chạm thẻ mở **G08**.
///
/// SECURITY (`guardController.js:526-532`):
/// - CHỈ hiển thị nút chuyển sang `in_progress` hoặc `handed_over` — TUYỆT ĐỐI KHÔNG có `'closed'`.
/// - Khi sự cố đã `handed_over` hoặc `closed`, vô hiệu hóa hoàn toàn chỉnh sửa.
class GuardIncidentsTab extends StatefulWidget {
  const GuardIncidentsTab({super.key, required this.state});

  final GuardSafetyState state;

  @override
  State<GuardIncidentsTab> createState() => _GuardIncidentsTabState();
}

class _GuardIncidentsTabState extends State<GuardIncidentsTab> {
  String _filter = 'all';

  List<GuardIncident> _sortedAndFiltered(List<GuardIncident> source) {
    final sorted = [...source]
      ..sort((a, b) {
        final sevDiff = a.severityRank.compareTo(b.severityRank);
        if (sevDiff != 0) return sevDiff;
        final ta = a.effectiveReportedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final tb = b.effectiveReportedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return tb.compareTo(ta);
      });
    return sorted
        .where(
          (i) => switch (_filter) {
            'emergency' => i.severity == 'emergency',
            'serious' => i.severity == 'serious',
            'normal' => i.severity == 'normal',
            'open' => i.isOpen || i.isInProgress,
            _ => true,
          },
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardSafetyBloc>();
    final state = widget.state;
    final sem = context.semantic;
    final openCount = state.incidents.where((i) => i.isOpen || i.isInProgress).length;
    final handedOverCount = state.incidents.where((i) => i.isHandedOver).length;
    final emergencyCount = state.incidents.where((i) => i.severity == 'emergency').length;
    final seriousCount = state.incidents.where((i) => i.severity == 'serious').length;
    final normalCount = state.incidents.where((i) => i.severity == 'normal').length;
    final visible = _sortedAndFiltered(state.incidents);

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
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: 'Tất cả',
              count: state.incidents.length,
              selected: _filter == 'all',
              onSelected: (_) => setState(() => _filter = 'all'),
            ),
            AppFilterChip(
              label: 'Khẩn cấp',
              count: emergencyCount,
              selected: _filter == 'emergency',
              onSelected: (_) => setState(() => _filter = 'emergency'),
            ),
            AppFilterChip(
              label: 'Nghiêm trọng',
              count: seriousCount,
              selected: _filter == 'serious',
              onSelected: (_) => setState(() => _filter = 'serious'),
            ),
            AppFilterChip(
              label: 'Bình thường',
              count: normalCount,
              selected: _filter == 'normal',
              onSelected: (_) => setState(() => _filter = 'normal'),
            ),
            AppFilterChip(
              label: 'Đang mở',
              count: openCount,
              selected: _filter == 'open',
              onSelected: (_) => setState(() => _filter = 'open'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.incidents.isEmpty)
          const AppCard(child: Text('Chưa ghi nhận sự cố an ninh nào.'))
        else if (visible.isEmpty)
          AppFilterEmptyState(
            title: 'Không có sự cố phù hợp bộ lọc',
            message: 'Chưa có sự cố nào thuộc mức độ hoặc trạng thái đang chọn.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: () => setState(() => _filter = 'all'),
          )
        else
          for (final incident in visible) ...[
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
      _ => ('Bình thường', StatusTone.neutral),
    };

    return AppCard(
      onTap: () => showGuardIncidentDetailSheet(
        context,
        incident: incident,
        busy: busy,
        onUpdateStatus: (nextStatus, note) => bloc.add(
          GuardIncidentStatusUpdated(
            incidentId: incident.id,
            currentStatus: incident.status,
            nextStatus: nextStatus,
            resolutionNote: note,
          ),
        ),
      ),
      semanticLabel: 'Chi tiết sự cố $categoryLabel tại ${incident.location}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('$categoryLabel · ${incident.location}', style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (incident.effectiveReportedAt != null) Formatters.dateTime(incident.effectiveReportedAt),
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
