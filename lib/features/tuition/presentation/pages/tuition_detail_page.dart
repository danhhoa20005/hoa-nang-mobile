import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../parent_home/presentation/widgets/selection_scope.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/tuition_entities.dart';
import '../bloc/tuition_detail_bloc.dart';
import '../widgets/tuition_cards.dart';
import '../widgets/tuition_receipt_sheet.dart';

/// `/parent/tuition/:invoiceId` — chi tiết khoản phí, lịch sử thanh toán (chạm xem biên lai) và điều chỉnh.
class TuitionDetailPage extends StatelessWidget {
  const TuitionDetailPage({super.key, required this.invoiceId, this.initialInvoice});

  final String invoiceId;
  final TuitionInvoice? initialInvoice;

  @override
  Widget build(BuildContext context) {
    final studentId = initialInvoice?.studentId ?? context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<TuitionDetailBloc>();
        if (initialInvoice != null || (studentId != null && studentId.isNotEmpty)) {
          bloc.add(TuitionDetailStarted(invoiceId: invoiceId, initialInvoice: initialInvoice, studentId: studentId));
        }
        return bloc;
      },
      child: _TuitionDetailView(invoiceId: invoiceId, initialInvoice: initialInvoice),
    );
  }
}

class _TuitionDetailView extends StatelessWidget {
  const _TuitionDetailView({required this.invoiceId, this.initialInvoice});

  final String invoiceId;
  final TuitionInvoice? initialInvoice;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TuitionDetailBloc>()..add(const TuitionDetailRefreshed());
    await awaitBlocIdle(bloc, (s) => s.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = BlocConsumer<TuitionDetailBloc, TuitionDetailState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
      listener: (context, state) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
      builder: (context, state) => AsyncContent(
        status: state.status,
        failure: state.failure,
        lastUpdated: state.lastUpdated,
        onRetry: () => context.read<TuitionDetailBloc>().add(const TuitionDetailRefreshed()),
        onRefresh: () => _refresh(context),
        builder: (_) => _InvoiceDetailBody(state: state),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tuitionDetailTitle)),
      body: initialInvoice != null
          ? content
          : ChildScope(
              onChanged: (child) => context.read<TuitionDetailBloc>().add(
                TuitionDetailStarted(invoiceId: invoiceId, studentId: child.id),
              ),
              builder: (_, _) => content,
            ),
    );
  }
}

class _InvoiceDetailBody extends StatelessWidget {
  const _InvoiceDetailBody({required this.state});

  final TuitionDetailState state;

  @override
  Widget build(BuildContext context) {
    final invoice = state.invoice!;
    final l10n = context.l10n;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        _BreakdownCard(invoice: invoice),
        if (state.lastUpdated != null) ...[
          const SizedBox(height: AppSpacing.xs),
          LastUpdatedLabel(time: state.lastUpdated),
        ],
        AppSectionHeader(title: l10n.tuitionPaymentsTitle),
        _PaymentsSection(state: state),
        AppSectionHeader(title: l10n.tuitionAdjustmentsTitle),
        _AdjustmentsSection(state: state),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.invoice});

  final TuitionInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(l10n.tuitionPeriod(invoice.period), style: theme.textTheme.titleLarge)),
              const SizedBox(width: AppSpacing.xs),
              Flexible(child: TuitionStatusChips(invoice: invoice)),
            ],
          ),
          if (invoice.studentName.isNotEmpty || invoice.className.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              [invoice.studentName, invoice.className].where((s) => s.isNotEmpty).join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const Divider(height: AppSpacing.lg),
          Text(l10n.tuitionBreakdownTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          InfoRow(
            icon: Icons.school_outlined,
            label: l10n.tuitionBaseFee,
            value: Formatters.money(invoice.tuitionBase, locale),
          ),
          if (invoice.mealFee > 0)
            InfoRow(
              icon: Icons.restaurant_outlined,
              label: l10n.tuitionMealFee,
              value: Formatters.money(invoice.mealFee, locale),
            ),
          if (invoice.busFee > 0)
            InfoRow(
              icon: Icons.directions_bus_outlined,
              label: l10n.tuitionBusFee,
              value: Formatters.money(invoice.busFee, locale),
            ),
          if (invoice.extraFee > 0)
            InfoRow(
              icon: Icons.add_box_outlined,
              label: l10n.tuitionExtraFee,
              value: Formatters.money(invoice.extraFee, locale),
            ),
          for (final item in invoice.additionalItems)
            InfoRow(icon: Icons.list_alt_outlined, label: item.name, value: Formatters.money(item.amount, locale)),
          if (invoice.discount > 0)
            InfoRow(
              icon: Icons.discount_outlined,
              label: l10n.tuitionDiscount,
              value: '-${Formatters.money(invoice.discount, locale)}',
            ),
          const Divider(height: AppSpacing.lg),
          InfoRow(
            icon: Icons.payments_outlined,
            label: l10n.tuitionTotalAmount,
            value: Formatters.money(invoice.totalAmount, locale),
          ),
          InfoRow(
            icon: Icons.check_circle_outline,
            label: l10n.tuitionPaidAmount,
            value: Formatters.money(invoice.paidAmount, locale),
          ),
          InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.tuitionRemainingAmount,
            value: Formatters.money(invoice.remainingAmount, locale),
          ),
          if (invoice.dueDate != null)
            InfoRow(
              icon: Icons.event_outlined,
              label: l10n.tuitionDueDate,
              value: Formatters.date(invoice.dueDate, locale),
            ),
          if (invoice.note.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text(invoice.note, style: theme.textTheme.bodySmall),
          ],
          if (invoice.cancelReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(invoice.cancelReason, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ],
        ],
      ),
    );
  }
}

class _PaymentsSection extends StatelessWidget {
  const _PaymentsSection({required this.state});

  final TuitionDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return switch (state.paymentsStatus) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
      LoadStatus.failure when state.paymentsFailure != null => AppCard(
        child: AppErrorState(
          failure: state.paymentsFailure!,
          compact: true,
          onRetry: () => context.read<TuitionDetailBloc>().add(const TuitionDetailRefreshed()),
        ),
      ),
      LoadStatus.empty => AppCard(
        child: Text(
          l10n.tuitionPaymentsEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
      _ => Column(
        children: [
          for (var i = 0; i < state.payments.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            AppCard(
              onTap: () => showTuitionReceiptSheet(context, paymentId: state.payments[i].id),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Formatters.money(state.payments[i].amount, locale), style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (state.payments[i].receiptNumber.isNotEmpty) state.payments[i].receiptNumber,
                            paymentMethodLabel(context, state.payments[i].method),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          Formatters.dateTime(state.payments[i].paidAt, locale),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.tuitionTapToViewReceipt,
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.receipt_outlined, color: theme.colorScheme.primary),
                ],
              ),
            ),
          ],
        ],
      ),
    };
  }
}

class _AdjustmentsSection extends StatelessWidget {
  const _AdjustmentsSection({required this.state});

  final TuitionDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return switch (state.adjustmentsStatus) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
      LoadStatus.failure when state.adjustmentsFailure != null => AppCard(
        child: AppErrorState(
          failure: state.adjustmentsFailure!,
          compact: true,
          onRetry: () => context.read<TuitionDetailBloc>().add(const TuitionDetailRefreshed()),
        ),
      ),
      LoadStatus.empty => AppCard(
        child: Text(
          l10n.tuitionAdjustmentsEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
      _ => Column(
        children: [
          for (var i = 0; i < state.adjustments.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      adjustmentPresentation(context, state.adjustments[i].type).chip(dense: true),
                      const Spacer(),
                      Text(Formatters.money(state.adjustments[i].amount, locale), style: theme.textTheme.titleSmall),
                    ],
                  ),
                  if (state.adjustments[i].reason.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(state.adjustments[i].reason, style: theme.textTheme.bodyMedium),
                  ],
                  if (state.adjustments[i].createdAt != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      Formatters.dateTime(state.adjustments[i].createdAt, locale),
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    };
  }
}
