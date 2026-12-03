import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_pending_queue_bloc.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet Cảnh báo tài chính (`AC10`), mở từ `AC01` Tổng quan và `AC09` Sổ quỹ.
///
/// NOTE: Chỉ tổng hợp ngoại lệ thực tế với ngôn từ nghiệp vụ trung tính (TUYỆT ĐỐI không suy diễn gian lận):
/// nợ học phí quá hạn, bút toán sổ quỹ thiếu chứng từ/mã giao dịch, chênh lệch hoặc chưa đối soát cuối ngày,
/// thay đổi dữ liệu nguồn sau chốt kỳ (`sourceChanged`), và cờ rà soát bảng lương (`salaryReviewCount`/`deductionShortfall`).
Future<void> showAccountantFinancialAlertsSheet(
  BuildContext context, {
  required AccountingMonth month,
  AccountantPendingQueueBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider.value(
            value: bloc..add(AccountantPendingQueueLoaded(month)),
            child: _FinancialAlertsBody(month: month),
          )
        : BlocProvider(
            create: (_) => sl<AccountantPendingQueueBloc>()..add(AccountantPendingQueueLoaded(month)),
            child: _FinancialAlertsBody(month: month),
          ),
  );
}

class _FinancialAlertsBody extends StatelessWidget {
  const _FinancialAlertsBody({required this.month});

  final AccountingMonth month;

  String _routeForTarget(FinancialAlertTarget target) => switch (target) {
    FinancialAlertTarget.tuition => AppPaths.accountantTuition,
    FinancialAlertTarget.expenses => AppPaths.accountantExpenses,
    FinancialAlertTarget.cashbook => AppPaths.accountantCashbook,
  };

  String _ctaForTarget(FinancialAlertTarget target) => switch (target) {
    FinancialAlertTarget.tuition => 'Mở Học phí & Công nợ',
    FinancialAlertTarget.expenses => 'Mở Chi phí & Bảng lương',
    FinancialAlertTarget.cashbook => 'Mở Sổ quỹ & Đối soát',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantPendingQueueBloc, AccountantPendingQueueState>(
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
                    'Cảnh báo tài chính',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${month.displayLabel} · ${state.alerts.length} mục cần rà soát',
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  ),
                  trailing: AppStatusChip(
                    dense: true,
                    label: state.alerts.isEmpty ? 'Ổn định' : '${state.alerts.length} lưu ý',
                    tone: state.alerts.isEmpty ? StatusTone.success : StatusTone.warning,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const AppNoticeBanner(
                  tone: StatusTone.info,
                  message: 'Tổng hợp các mục cần đối chiếu và bổ sung chứng từ theo số liệu hệ thống hiện tại.',
                ),
                if (state.hasPartialFailures) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppNoticeBanner(
                    tone: StatusTone.warning,
                    message: 'Một số nguồn cảnh báo chưa tải được: ${state.failedSources.join(', ')}.',
                    actionLabel: 'Thử lại',
                    onAction: () => context.read<AccountantPendingQueueBloc>().add(AccountantPendingQueueLoaded(month)),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                if (state.status == LoadStatus.loading || state.status == LoadStatus.initial)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.status == LoadStatus.failure && state.failure != null)
                  AppErrorState(
                    failure: state.failure!,
                    onRetry: () => context.read<AccountantPendingQueueBloc>().add(AccountantPendingQueueLoaded(month)),
                  )
                else if (state.alerts.isEmpty)
                  const AppEmptyState(
                    title: 'Không ghi nhận cảnh báo tài chính',
                    message: 'Các nguồn đã tải trong kỳ này chưa phát sinh công nợ quá hạn hay chênh lệch đối soát.',
                    icon: Icons.verified_outlined,
                  )
                else ...[
                  for (final alert in state.alerts) ...[
                    _FinancialAlertCard(
                      alert: alert,
                      ctaLabel: _ctaForTarget(alert.target),
                      onOpen: () {
                        final parentCtx = Navigator.of(context).context;
                        Navigator.of(context).pop();
                        GoRouter.maybeOf(parentCtx)?.go(_routeForTarget(alert.target));
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
                if (state.lastUpdated != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  LastUpdatedLabel(time: state.lastUpdated),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FinancialAlertCard extends StatelessWidget {
  const _FinancialAlertCard({required this.alert, required this.ctaLabel, required this.onOpen});

  final FinancialAlertItem alert;
  final String ctaLabel;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (tone, icon) = switch (alert.severity) {
      FinancialAlertSeverity.high => (StatusTone.danger, Icons.warning_amber_rounded),
      FinancialAlertSeverity.medium => (StatusTone.warning, Icons.fact_check_outlined),
      FinancialAlertSeverity.info => (StatusTone.info, Icons.info_outline_rounded),
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(alert.title, style: theme.textTheme.titleSmall),
            subtitle: Text(
              AccountingStatusHelpers.alertCategoryLabel(alert.category),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(
              dense: true,
              label: alert.metricText.isEmpty ? 'Lưu ý' : alert.metricText,
              tone: tone,
              icon: icon,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(alert.detail, style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted, height: 1.4)),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              label: ctaLabel,
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: onOpen,
            ),
          ),
        ],
      ),
    );
  }
}
