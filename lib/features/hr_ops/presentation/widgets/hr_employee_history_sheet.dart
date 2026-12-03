import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../bloc/hr_directory_bloc.dart';

/// Mở bottom sheet xem lịch sử biến động hồ sơ nhân sự (`GET /hr/employees/:id/history`).
Future<void> showHrEmployeeHistorySheet(
  BuildContext context, {
  required HrDirectoryBloc bloc,
  required HrEmployee employee,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<HrDirectoryBloc>.value(
      value: bloc,
      child: _HrEmployeeHistorySheet(employee: employee),
    ),
  );
}

class _HrEmployeeHistorySheet extends StatelessWidget {
  const _HrEmployeeHistorySheet({required this.employee});

  final HrEmployee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lịch sử biến động — ${employee.fullName}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<HrDirectoryBloc, HrDirectoryState>(
            buildWhen: (p, c) => p.historyStatus != c.historyStatus || p.historyEntries != c.historyEntries,
            builder: (context, state) {
              if (state.historyStatus == LoadStatus.loading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state.historyEntries.isEmpty) {
                return const AppEmptyState(
                  title: 'Chưa có lịch sử biến động',
                  message: 'Các thay đổi hợp đồng, chức danh và lương sẽ được ghi nhận tại đây.',
                  icon: Icons.history_rounded,
                );
              }
              return Column(
                children: [
                  for (final entry in state.historyEntries) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppCardHeader(
                            title: Text(_actionLabel(entry.action), style: theme.textTheme.titleSmall),
                            subtitle: Text(
                              'Bởi @${entry.actorUsername} · ${Formatters.dateTime(entry.occurredAt)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                            trailing: AppStatusChip(label: entry.action, tone: StatusTone.info, dense: true),
                          ),
                          if (entry.reason.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text('Lý do: ${entry.reason}', style: theme.textTheme.bodySmall),
                          ],
                          if (entry.changedFields.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              'Trường thay đổi: ${entry.changedFields.join(', ')}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  static String _actionLabel(String action) => switch (action) {
    'EMPLOYEE_CREATED' => 'Khởi tạo hồ sơ',
    'EMPLOYEE_UPDATED' => 'Cập nhật hồ sơ',
    'EMPLOYEE_RESIGNED' => 'Đánh dấu nghỉ việc',
    _ => action,
  };
}
