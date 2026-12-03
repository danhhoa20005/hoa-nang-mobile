import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_kitchen_history_bloc.dart';
import 'chef_reconciliation_review_section.dart';

export 'chef_kitchen_history_tx_view.dart';

/// Tab 2 của `CH11`: Lịch sử sổ kiểm thực 3 bước (`GET /nutrition/food-inspections`, chỉ đọc).
class KitchenHistoryInspectionsView extends StatelessWidget {
  const KitchenHistoryInspectionsView({super.key, required this.state});

  final ChefKitchenHistoryState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefKitchenHistoryBloc>();
    final theme = Theme.of(context);
    if (state.inspectionsStatus == LoadStatus.loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.inspectionsStatus == LoadStatus.failure && state.inspectionsFailure != null) {
      return AppErrorState(
        failure: state.inspectionsFailure!,
        onRetry: () => bloc.add(const ChefKitchenHistoryInspectionsLoaded()),
      );
    }
    if (state.inspections.isEmpty) {
      return const AppEmptyState(title: 'Chưa có lịch sử sổ kiểm thực 3 bước', icon: Icons.fact_check_outlined);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in state.inspections) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(
                    '${KitchenMealSlot.labelFor(item.mealType)} · '
                    '${item.mealDateKey.isNotEmpty ? Formatters.dateKeyDisplay(item.mealDateKey) : Formatters.date(item.mealDate)}',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    [
                      if (item.inspectorName.isNotEmpty) 'Người kiểm: ${item.inspectorName}',
                      if (item.updatedAt != null) Formatters.dateTime(item.updatedAt),
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: item.stageLabel,
                    tone: item.isReady ? StatusTone.success : (item.isHeld ? StatusTone.danger : StatusTone.info),
                    dense: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _stepChip('B1', item.step1?.passed),
                    _stepChip('B2', item.step2?.passed),
                    _stepChip('B3', item.step3?.passed),
                  ],
                ),
                if (item.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Ghi chú: ${item.notes.trim()}', style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  static Widget _stepChip(String code, bool? passed) => AppStatusChip(
    label: passed == true ? '$code: Đạt' : (passed == false ? '$code: Chưa đạt' : '$code: —'),
    tone: passed == true ? StatusTone.success : (passed == false ? StatusTone.danger : StatusTone.neutral),
    dense: true,
  );
}

/// Tab 3 của `CH11`: Lịch sử sổ lưu mẫu 24h (`GET /nutrition/food-samples`, chỉ đọc).
class KitchenHistorySamplesView extends StatelessWidget {
  const KitchenHistorySamplesView({super.key, required this.state});

  final ChefKitchenHistoryState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefKitchenHistoryBloc>();
    final theme = Theme.of(context);
    if (state.samplesStatus == LoadStatus.loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.samplesStatus == LoadStatus.failure && state.samplesFailure != null) {
      return AppErrorState(
        failure: state.samplesFailure!,
        onRetry: () => bloc.add(const ChefKitchenHistorySamplesLoaded()),
      );
    }
    if (state.samples.isEmpty) {
      return const AppEmptyState(title: 'Chưa có lịch sử mẫu lưu 24h', icon: Icons.science_outlined);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in state.samples) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(s.dishName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    '${s.sampleCode} · ${KitchenMealSlot.labelFor(s.mealType)} · '
                    '${s.sampleWeightGram.round()}${s.sampleUnit} · ${s.storageTemperature}°C (${s.storageFridge})',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: s.statusLabel,
                    tone: switch (s.status) {
                      'disposed_normal' => StatusTone.success,
                      'investigating' => StatusTone.warning,
                      'sent_to_lab' => StatusTone.danger,
                      _ => StatusTone.info,
                    },
                    dense: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    if (s.storedAt != null) 'Lưu: ${Formatters.dateTime(s.storedAt)}',
                    if (s.storedByName.isNotEmpty) 'Bởi ${s.storedByName}',
                    if (s.disposedAt != null) 'Hủy/xử lý: ${Formatters.dateTime(s.disposedAt)}',
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                if (s.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Ghi chú: ${s.notes.trim()}', style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

/// Tab 4 của `CH11`: Tra cứu đối soát suất ăn cuối ngày theo ngày (`GET /nutrition/servings/reconciliation`, chỉ đọc).
class KitchenHistoryReconciliationView extends StatelessWidget {
  const KitchenHistoryReconciliationView({super.key, required this.state});

  final ChefKitchenHistoryState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefKitchenHistoryBloc>();
    final selectedDate = SchoolTime.parseDateKey(state.reconciliationDateKey) ?? SchoolTime.now();
    final report = state.reconciliation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDateSelector(
          date: selectedDate,
          onChanged: (d) => bloc.add(ChefKitchenHistoryReconciliationLoaded(dateKey: SchoolTime.dateKey(d))),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.reconciliationStatus == LoadStatus.loading)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.reconciliationStatus == LoadStatus.failure && state.reconciliationFailure != null)
          AppErrorState(
            failure: state.reconciliationFailure!,
            onRetry: () => bloc.add(ChefKitchenHistoryReconciliationLoaded(dateKey: state.reconciliationDateKey)),
          )
        else if (report == null || (report.rows.isEmpty && report.stockMovements.isEmpty))
          const AppEmptyState(title: 'Chưa có dữ liệu đối soát cho ngày này', icon: Icons.assignment_outlined)
        else ...[
          if (report.closing != null) ...[
            LucianInlineAlert(
              tone: LucianAlertTone.success,
              title: 'Đã chốt sổ ngày ${Formatters.dateKeyDisplay(report.dateKey)}',
              message:
                  '${report.closing!.closedAt != null ? 'Lúc ${Formatters.dateTime(report.closing!.closedAt)} · ' : ''}'
                  'Còn lại: ${report.closing!.leftoverCookedCount} · Hủy: ${report.closing!.disposedCookedCount}'
                  '${report.closing!.note.isNotEmpty ? ' · ${report.closing!.note}' : ''}',
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          ChefReconciliationReviewSection(report: report),
        ],
      ],
    );
  }
}
