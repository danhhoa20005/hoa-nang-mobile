import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/hr_guards.dart';
import '../bloc/hr_payroll_comms_bloc.dart';
import 'hr_audit_detail_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 3 của Tab 4 (`HR13`) — Nhật ký kiểm toán HR (`GET /hr/audit`, `GET /hr/audit/:source/:id`)
/// kèm bộ lọc nhanh "Duyệt nghỉ & Công" và trang chi tiết diff `before`/`after` bất biến.
class HrAuditTab extends StatefulWidget {
  const HrAuditTab({super.key, required this.state});

  final HrPayrollCommsState state;

  @override
  State<HrAuditTab> createState() => _HrAuditTabState();
}

class _HrAuditTabState extends State<HrAuditTab> {
  bool _approvalsPresetActive = false;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final state = widget.state;
    final theme = Theme.of(context);
    final visibleRows = _approvalsPresetActive
        ? state.auditRows.where((r) => r.category == 'leave' || r.category == 'timekeeping').toList(growable: false)
        : state.auditRows;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: 'Tất cả nhóm',
                selected: !_approvalsPresetActive && state.selectedAuditCategory == null,
                onSelected: (_) {
                  setState(() => _approvalsPresetActive = false);
                  bloc.add(const HrAuditCategoryChanged(null));
                },
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: 'Duyệt nghỉ & Công',
                selected: _approvalsPresetActive,
                onSelected: (_) {
                  setState(() => _approvalsPresetActive = true);
                  if (state.selectedAuditCategory != null) {
                    bloc.add(const HrAuditCategoryChanged(null));
                  }
                },
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final opt in state.auditOptions) ...[
                AppFilterChip(
                  label: opt.label,
                  selected: !_approvalsPresetActive && state.selectedAuditCategory == opt.value,
                  onSelected: (_) {
                    setState(() => _approvalsPresetActive = false);
                    bloc.add(HrAuditCategoryChanged(opt.value));
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (visibleRows.isEmpty && !state.loadingMoreAudit)
          _approvalsPresetActive
              ? AppFilterEmptyState(
                  title: 'Không có nhật ký Duyệt nghỉ & Công',
                  message: 'Thử tải thêm nhật ký hoặc chuyển sang xem tất cả nhóm kiểm toán.',
                  clearLabel: 'Xóa bộ lọc',
                  onClearFilter: () => setState(() => _approvalsPresetActive = false),
                )
              : const AppEmptyState(
                  title: 'Chưa có bản ghi nhật ký kiểm toán',
                  message: 'Nhật ký truy cập & thay đổi hồ sơ, phân công, công và lương sẽ hiển thị tại đây.',
                  icon: Icons.fact_check_outlined,
                )
        else ...[
          for (final row in visibleRows) ...[
            AppCard(
              onTap: () => showHrAuditDetailSheet(context, entry: row),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text(row.action, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      '${row.actorName} (${HrHierarchyGuard.roleLabel(row.actorRole)}) · ${Formatters.dateTime(row.occurredAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: AppStatusChip(
                      label: row.operation == 'blocked' ? 'Bị chặn' : HrStatusDisplay.auditCategoryLabel(row.category),
                      tone: row.operation == 'blocked' ? StatusTone.danger : StatusTone.info,
                      dense: true,
                    ),
                  ),
                  if (row.targetLabel.isNotEmpty || row.targetType.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Đối tượng: ${row.targetLabel.isNotEmpty ? row.targetLabel : row.targetType}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (row.reason.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text('Lý do: ${row.reason}', style: theme.textTheme.bodySmall),
                  ],
                  if (row.changes.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Thay đổi: ${row.changes.join(', ')}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (state.hasMoreAudit)
            AppButton(
              label: 'Tải thêm nhật ký',
              variant: AppButtonVariant.outlined,
              loading: state.loadingMoreAudit,
              onPressed: () => bloc.add(const HrAuditLoadMoreRequested()),
            ),
        ],
      ],
    );
  }
}
