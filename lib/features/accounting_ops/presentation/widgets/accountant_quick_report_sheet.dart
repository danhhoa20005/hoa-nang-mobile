import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_quick_report_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet Báo cáo nhanh (`AC12`), mở từ `AC01` Tổng quan và `AC09` Sổ quỹ:
/// - So sánh 3 tháng gần nhất (`GET /reports/accounting-summary`, `/reports/finance`)
/// - Kho báo cáo định kỳ đã lưu (`GET /reports` & `GET /reports/:id`)
/// - Ghi rõ mốc "Cập nhật lúc" và phạm vi Web cho xuất Excel / đối chiếu chuyên sâu.
Future<void> showAccountantQuickReportSheet(
  BuildContext context, {
  required AccountingMonth month,
  AccountantQuickReportBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider.value(
            value: bloc..add(AccountantQuickReportLoaded(month)),
            child: _QuickReportBody(month: month),
          )
        : BlocProvider(
            create: (_) => sl<AccountantQuickReportBloc>()..add(AccountantQuickReportLoaded(month)),
            child: _QuickReportBody(month: month),
          ),
  );
}

class _QuickReportBody extends StatelessWidget {
  const _QuickReportBody({required this.month});

  final AccountingMonth month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantQuickReportBloc, AccountantQuickReportState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCardHeader(
                  title: Text(
                    'Báo cáo nhanh',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'So sánh 3 tháng gần nhất đến ${month.displayLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  ),
                ),
                if (state.lastUpdated != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  LastUpdatedLabel(time: state.lastUpdated),
                ],
                const SizedBox(height: AppSpacing.xs),
                const AppNoticeBanner(
                  tone: StatusTone.info,
                  message:
                      'Báo cáo nhanh hỗ trợ theo dõi số liệu trên di động. Xuất Excel và đối chiếu sổ chi tiết được thực hiện trên bản Web.',
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.status == LoadStatus.loading || state.status == LoadStatus.initial)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.status == LoadStatus.failure && state.failure != null)
                  AppErrorState(
                    failure: state.failure!,
                    onRetry: () => context.read<AccountantQuickReportBloc>().add(AccountantQuickReportLoaded(month)),
                  )
                else ...[
                  Text('So sánh 3 tháng gần nhất', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  for (final entry in state.comparisons) ...[
                    _MonthlyComparisonCard(entry: entry),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text('Báo cáo định kỳ đã lưu (${state.savedReports.length})', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  if (state.savedReportsFailure != null)
                    AppNoticeBanner(
                      tone: StatusTone.warning,
                      message: 'Chưa tải được kho báo cáo đã lưu: ${state.savedReportsFailure!.message}',
                      actionLabel: 'Thử lại',
                      onAction: () => context.read<AccountantQuickReportBloc>().add(AccountantQuickReportLoaded(month)),
                    )
                  else if (state.savedReports.isEmpty)
                    const AppEmptyState(
                      title: 'Chưa có báo cáo định kỳ đã lưu',
                      message: 'Các báo cáo tổng hợp được lưu từ hệ thống sẽ xuất hiện tại đây.',
                      icon: Icons.bar_chart_outlined,
                    )
                  else
                    for (final report in state.savedReports) ...[
                      _SavedReportRow(
                        report: report,
                        selected: state.selectedReport?.id == report.id,
                        onTap: () =>
                            context.read<AccountantQuickReportBloc>().add(AccountantSavedReportDetailLoaded(report.id)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  if (state.detailStatus == LoadStatus.loading)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.detailStatus == LoadStatus.failure && state.detailFailure != null)
                    AppNoticeBanner(
                      tone: StatusTone.warning,
                      message: 'Không tải được chi tiết báo cáo: ${state.detailFailure!.message}',
                    )
                  else if (state.selectedReport != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SavedReportDetailCard(report: state.selectedReport!),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthlyComparisonCard extends StatelessWidget {
  const _MonthlyComparisonCard({required this.entry});

  final MonthlyComparisonEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final s = entry.summary;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(entry.month.displayLabel, style: theme.textTheme.titleSmall),
            trailing: s == null
                ? const AppStatusChip(dense: true, label: 'Chưa tải được', tone: StatusTone.warning)
                : AppStatusChip(
                    dense: true,
                    label: s.recordedNet >= 0 ? 'Ròng dương' : 'Ròng âm',
                    tone: s.recordedNet >= 0 ? StatusTone.success : StatusTone.warning,
                  ),
          ),
          if (s == null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                entry.failure?.message ?? 'Không thể tải dữ liệu tháng này',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              ),
            )
          else ...[
            const SizedBox(height: AppSpacing.xs),
            MoneyRow(label: 'Thu học phí', value: Formatters.money(s.tuitionIncome), valueColor: semantic.success),
            MoneyRow(label: 'Tổng chi & Lương', value: Formatters.money(s.totalOutflow), valueColor: semantic.danger),
            MoneyRow(label: 'Chênh lệch ròng', value: Formatters.money(s.recordedNet), emphasize: true),
            if (s.overdue > 0)
              MoneyRow(label: 'Học phí quá hạn', value: Formatters.money(s.overdue), valueColor: semantic.danger),
          ],
        ],
      ),
    );
  }
}

class _SavedReportRow extends StatelessWidget {
  const _SavedReportRow({required this.report, required this.selected, required this.onTap});

  final SavedPeriodicReport report;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return AppCard(
      onTap: onTap,
      color: selected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25) : null,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: AppCardHeader(
        title: Text(
          '${AccountingStatusHelpers.reportTypeLabel(report.reportType)} · ${report.periodValue}',
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          '${AccountingStatusHelpers.reportPeriodLabel(report.period)} · ${report.generatedByName} · ${Formatters.dateTime(report.generatedAt)}',
          style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
        ),
        trailing: AppStatusChip(
          dense: true,
          label: report.status == 'published' ? 'Đã công bố' : 'Bản nháp',
          tone: report.status == 'published' ? StatusTone.success : StatusTone.neutral,
        ),
      ),
    );
  }
}

class _SavedReportDetailCard extends StatelessWidget {
  const _SavedReportDetailCard({required this.report});

  final SavedPeriodicReport report;

  String _formatValue(Object? raw) {
    if (raw == null) return '—';
    if (raw is int) return '$raw';
    if (raw is double) return raw.toStringAsFixed(1);
    if (raw is bool) return raw ? 'Có' : 'Không';
    if (raw is List) return '${raw.length} mục';
    if (raw is Map) return '${raw.length} trường';
    return raw.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scalarEntries = report.data.entries.take(10).toList(growable: false);
    return AppCard(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chi tiết báo cáo ${AccountingStatusHelpers.reportTypeLabel(report.reportType)} (${report.periodValue})',
            style: theme.textTheme.titleSmall,
          ),
          const Divider(height: AppSpacing.md),
          InfoRow(icon: Icons.person_outline_rounded, label: 'Người lập', value: report.generatedByName),
          InfoRow(icon: Icons.schedule_rounded, label: 'Thời điểm lưu', value: Formatters.dateTime(report.generatedAt)),
          if (report.note.isNotEmpty) InfoRow(icon: Icons.notes_rounded, label: 'Ghi chú', value: report.note),
          if (scalarEntries.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            for (final entry in scalarEntries) MoneyRow(label: entry.key, value: _formatValue(entry.value)),
          ],
        ],
      ),
    );
  }
}
