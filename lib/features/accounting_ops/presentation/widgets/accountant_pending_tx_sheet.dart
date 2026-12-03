import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_pending_queue_bloc.dart';
import 'accountant_tx_detail_sheet.dart';

/// Bottom sheet Giao dịch cần xử lý (`AC05`) — gom các hàng đợi thực tế chờ Kế toán giải ngân/rà soát:
/// hoàn phí đã duyệt, đơn mua đã giao chưa chi hết, đề xuất vận hành đã duyệt, bảng lương đã xác nhận
/// và bút toán sổ quỹ thiếu chứng từ.
///
/// SECURITY: KHÔNG giả lập đối chiếu ngân hàng tự động và KHÔNG có nút phê duyệt trên vai trò Kế toán.
Future<void> showAccountantPendingTransactionsSheet(
  BuildContext context, {
  required AccountingMonth month,
  AccountantPendingQueueBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider.value(
            value: bloc..add(AccountantPendingQueueLoaded(month)),
            child: _PendingTransactionsBody(month: month),
          )
        : BlocProvider(
            create: (_) => sl<AccountantPendingQueueBloc>()..add(AccountantPendingQueueLoaded(month)),
            child: _PendingTransactionsBody(month: month),
          ),
  );
}

class _PendingTransactionsBody extends StatefulWidget {
  const _PendingTransactionsBody({required this.month});

  final AccountingMonth month;

  @override
  State<_PendingTransactionsBody> createState() => _PendingTransactionsBodyState();
}

class _PendingTransactionsBodyState extends State<_PendingTransactionsBody> {
  AccountantTxKind? _filter;

  static const _filters = <(AccountantTxKind?, String)>[
    (null, 'Tất cả'),
    (AccountantTxKind.refund, 'Hoàn phí'),
    (AccountantTxKind.purchaseOrder, 'Mua sắm'),
    (AccountantTxKind.operatingRequest, 'Vận hành'),
    (AccountantTxKind.payroll, 'Lương'),
    (AccountantTxKind.cashbookEntry, 'Sổ quỹ'),
  ];

  String _routeForKind(AccountantTxKind kind) => switch (kind) {
    AccountantTxKind.refund => AppPaths.accountantTuition,
    AccountantTxKind.purchaseOrder ||
    AccountantTxKind.operatingRequest ||
    AccountantTxKind.payroll => AppPaths.accountantExpenses,
    AccountantTxKind.cashbookEntry => AppPaths.accountantCashbook,
  };

  String _actionLabelForKind(AccountantTxKind kind) => switch (kind) {
    AccountantTxKind.refund => 'Mở mục Hoàn học phí',
    AccountantTxKind.purchaseOrder => 'Mở Chi mua sắm',
    AccountantTxKind.operatingRequest => 'Mở Chi vận hành',
    AccountantTxKind.payroll => 'Mở Bảng lương',
    AccountantTxKind.cashbookEntry => 'Mở Sổ quỹ & Đối soát',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantPendingQueueBloc, AccountantPendingQueueState>(
      builder: (context, state) {
        final visible = _filter == null
            ? state.transactions
            : state.transactions.where((t) => t.kind == _filter).toList(growable: false);

        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCardHeader(
                  title: Text(
                    'Giao dịch cần xử lý',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${widget.month.displayLabel} · ${state.transactions.length} khoản chờ giải ngân / rà soát',
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const AppNoticeBanner(
                  tone: StatusTone.info,
                  message:
                      'Chỉ tổng hợp các khoản đã được Ban Giám hiệu duyệt chờ chi và bút toán cần rà chứng từ. Không tự động đối chiếu ngân hàng.',
                ),
                if (state.hasPartialFailures) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppNoticeBanner(
                    tone: StatusTone.warning,
                    message: 'Chưa tải được một phần dữ liệu: ${state.failedSources.join(', ')}.',
                    actionLabel: 'Thử lại',
                    onAction: () =>
                        context.read<AccountantPendingQueueBloc>().add(AccountantPendingQueueLoaded(widget.month)),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (kind, label) in _filters) ...[
                        AppFilterChip(
                          label: label,
                          selected: _filter == kind,
                          onSelected: (_) => setState(() => _filter = kind),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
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
                    onRetry: () =>
                        context.read<AccountantPendingQueueBloc>().add(AccountantPendingQueueLoaded(widget.month)),
                  )
                else if (visible.isEmpty)
                  const AppEmptyState(
                    title: 'Không có giao dịch chờ xử lý',
                    message:
                        'Mọi khoản đã duyệt đều đã giải ngân và không có bút toán cần rà chứng từ trong bộ lọc này.',
                    icon: Icons.task_alt_rounded,
                  )
                else
                  for (final tx in visible) ...[
                    _PendingTxCard(
                      item: tx,
                      onTap: () {
                        final parentCtx = Navigator.of(context).context;
                        showAccountantTransactionDetailSheet(
                          context,
                          item: tx,
                          isPeriodClosed: state.isPeriodClosed,
                          primaryActionLabel: _actionLabelForKind(tx.kind),
                          onPrimaryAction: () {
                            Navigator.of(context).pop();
                            GoRouter.maybeOf(parentCtx)?.go(_routeForKind(tx.kind));
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PendingTxCard extends StatelessWidget {
  const _PendingTxCard({required this.item, required this.onTap});

  final AccountantTransactionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isPayroll = item.kind == AccountantTxKind.payroll;
    final amountText = isPayroll ? PrivacyMask.money(item.amount, revealed: false) : Formatters.money(item.amount);
    final (badgeLabel, badgeTone) = switch (item.kind) {
      AccountantTxKind.refund => ('Hoàn phí', StatusTone.danger),
      AccountantTxKind.purchaseOrder => ('Mua sắm', StatusTone.info),
      AccountantTxKind.operatingRequest => ('Vận hành', StatusTone.warning),
      AccountantTxKind.payroll => ('Lương', StatusTone.primary),
      AccountantTxKind.cashbookEntry => ('Cần rà', StatusTone.warning),
    };

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(item.title, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${item.counterparty}${item.code.isNotEmpty ? ' · ${item.code}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: badgeLabel, tone: badgeTone),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.issueWarning.isNotEmpty
                      ? item.issueWarning
                      : (item.note.isNotEmpty ? item.note : 'Chạm để xem chi tiết chứng từ'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: item.issueWarning.isNotEmpty ? semantic.warning : semantic.muted,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                amountText,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: item.isInflow ? semantic.success : semantic.danger,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
