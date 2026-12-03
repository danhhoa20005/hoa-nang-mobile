import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../bloc/hr_payroll_comms_bloc.dart';

/// Phân đoạn 3 của Tab 4 — Nhật ký kiểm toán HR (`GET /hr/audit`, `GET /hr/audit/options`).
class HrAuditTab extends StatelessWidget {
  const HrAuditTab({super.key, required this.state});

  final HrPayrollCommsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: 'Tất cả nhóm',
                selected: state.selectedAuditCategory == null,
                onSelected: (_) => bloc.add(const HrAuditCategoryChanged(null)),
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final opt in state.auditOptions) ...[
                AppFilterChip(
                  label: opt.label,
                  selected: state.selectedAuditCategory == opt.value,
                  onSelected: (_) => bloc.add(HrAuditCategoryChanged(opt.value)),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.auditRows.isEmpty && !state.loadingMoreAudit)
          const AppEmptyState(
            title: 'Chưa có bản ghi nhật ký kiểm toán',
            message: 'Nhật ký truy cập & thay đổi hồ sơ, phân công, công và lương sẽ hiển thị tại đây.',
            icon: Icons.fact_check_outlined,
          )
        else ...[
          for (final row in state.auditRows) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text(row.action, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      '${row.actorName} (${row.actorRole}) · ${Formatters.dateTime(row.occurredAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: AppStatusChip(
                      label: row.operation == 'blocked' ? 'Bị chặn' : row.category,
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
