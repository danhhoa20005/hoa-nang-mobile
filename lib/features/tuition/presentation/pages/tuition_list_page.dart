import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/tuition_entities.dart';
import '../bloc/tuition_list_bloc.dart';
import '../widgets/tuition_cards.dart';

/// `/parent/tuition` (P05) — danh sách hóa đơn học phí của bé đang chọn (CHỈ ĐỌC):
/// [HnPageHeading], thẻ tổng dư nợ pastel nắng ấm ([HnStatusHeroCard]), dải chỉ số **Lucian #098**,
/// danh sách hóa đơn nhóm trắng ([HnGroupedCard]) và khối giải thích/chi tiết khoản thu **Lucian #044**.
class TuitionListPage extends StatelessWidget {
  const TuitionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<TuitionListBloc>();
        if (selectedId != null) bloc.add(TuitionListStarted(selectedId));
        return bloc;
      },
      child: const _TuitionListView(),
    );
  }
}

class _TuitionListView extends StatelessWidget {
  const _TuitionListView();

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TuitionListBloc>()..add(const TuitionListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tuitionTitle)),
      body: ChildScope(
        onChanged: (child) => context.read<TuitionListBloc>().add(TuitionListStarted(child.id)),
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
              child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
                builder: (ctx, childState) {
                  final child = childState.selected;
                  if (child == null) return const SizedBox.shrink();
                  return HnContextSelectorCard(
                    leading: AppAvatar(name: child.fullName, size: 38),
                    title: child.fullName,
                    subtitle: child.className.isNotEmpty ? child.className : null,
                    semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                    onTap: childState.hasMultiple ? () => showChildPicker(ctx) : null,
                  );
                },
              ),
            ),
            Expanded(
              child: BlocConsumer<TuitionListBloc, TuitionListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<TuitionListBloc>().add(const TuitionListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.tuitionEmptyTitle,
                  emptyMessage: l10n.tuitionEmptyMessage,
                  emptyIcon: Icons.receipt_long_outlined,
                  builder: (_) => _InvoiceList(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceList extends StatelessWidget {
  const _InvoiceList({required this.state});

  final TuitionListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final locale = Localizations.localeOf(context).languageCode;
    final hasDue = state.totalRemaining > 0 && state.unpaidCount > 0;
    final paidCount = state.invoices.where((inv) => inv.status == 'paid').length;
    final latest = state.invoices.isNotEmpty ? state.invoices.first : null;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        const HnPageHeading(
          eyebrow: 'Tài chính học đường',
          title: 'Tổng quan học phí',
          subtitle: 'Tra cứu hóa đơn từng kỳ và biên lai đã xác nhận',
          padding: EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        HnStatusHeroCard(
          eyebrow: hasDue ? 'Học phí cần đối soát' : 'Hoàn tất học phí',
          headline: Formatters.money(state.totalRemaining, locale),
          subtitle: l10n.tuitionSummaryDueLabel,
          tone: hasDue ? HnHeroTone.warm : HnHeroTone.mint,
          // SECURITY/UX (Spec §11.5): không đặt linh vật bên cạnh số tiền còn nợ.
          mascotAsset: hasDue ? null : HoaNangKitAssets.mascotCelebrate,
          footer: hasDue
              ? Text(
                  l10n.tuitionSummaryUnpaidCount(state.unpaidCount),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                )
              : AppStatusChip(
                  label: l10n.tuitionSummaryAllPaid,
                  tone: StatusTone.success,
                  icon: Icons.check_circle_outline,
                  dense: true,
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: 'Tổng hóa đơn', value: '${state.invoices.length}'),
            HnStatItem(
              label: 'Chưa đóng đủ',
              value: '${state.unpaidCount}',
              accentColor: hasDue ? sem.warning : sem.neutral,
            ),
            HnStatItem(label: 'Đã hoàn tất', value: '$paidCount', accentColor: sem.success),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LastUpdatedLabel(time: state.lastUpdated),
        const AppSectionHeader(title: 'Danh sách hóa đơn', topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final invoice in state.invoices)
              _InvoiceGroupedRow(
                invoice: invoice,
                locale: locale,
                onTap: () => context.push(TuitionPaths.parentDetail(invoice.id), extra: invoice),
              ),
          ],
        ),
        const AppSectionHeader(title: 'Hướng dẫn & cơ cấu phí', topPadding: AppSpacing.md),
        LucianAccordion(
          initialOpenIndex: null,
          items: [
            if (latest != null)
              LucianAccordionItem(
                title: 'Cơ cấu khoản thu (${l10n.tuitionPeriod(latest.period)})',
                subtitle: 'Tổng ${Formatters.money(latest.totalAmount, locale)}',
                body: _InvoiceBreakdownPreview(invoice: latest, locale: locale),
              ),
            LucianAccordionItem(
              title: 'Hướng dẫn thanh toán & biên lai',
              subtitle: 'Tra cứu chỉ đọc, đối soát trực tiếp với kế toán',
              body: Text(
                l10n.tuitionReadOnlyNotice,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45),
              ),
            ),
            LucianAccordionItem(
              title: 'Lưu ý hạn đóng & biên lai điện tử',
              subtitle: 'Tự động cập nhật sau khi nhà trường xác nhận thu',
              body: Text(
                'Chạm vào từng hóa đơn trong danh sách để xem đầy đủ lịch sử giao dịch, khoản điều chỉnh và biên lai thu tiền chính thức.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InvoiceGroupedRow extends StatelessWidget {
  const _InvoiceGroupedRow({required this.invoice, required this.locale, required this.onTap});

  final TuitionInvoice invoice;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final act = context.activityColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HnIconPod.fromTone(
                asset: HoaNangKitAssets.moduleFees,
                tone: act.learning,
                size: 40,
                iconSize: 24,
                borderRadius: 12,
                elevated: false,
                fallbackIcon: Icons.receipt_long_rounded,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tuitionPeriod(invoice.period),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 5),
                    TuitionStatusChips(invoice: invoice),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.tuitionRemainingAmount}: ${Formatters.money(invoice.remainingAmount, locale)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: invoice.isOutstanding ? context.tactile.actionStrong : context.semantic.success,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.tuitionTotalAmount}: ${Formatters.money(invoice.totalAmount, locale)}'
                      '${invoice.dueDate != null ? ' · ${l10n.tuitionDueDate}: ${Formatters.date(invoice.dueDate, locale)}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceBreakdownPreview extends StatelessWidget {
  const _InvoiceBreakdownPreview({required this.invoice, required this.locale});

  final TuitionInvoice invoice;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (invoice.tuitionBase > 0)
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
            icon: Icons.add_circle_outline,
            label: l10n.tuitionExtraFee,
            value: Formatters.money(invoice.extraFee, locale),
          ),
        for (final extra in invoice.additionalItems)
          InfoRow(icon: Icons.receipt_outlined, label: extra.name, value: Formatters.money(extra.amount, locale)),
        if (invoice.discount > 0)
          InfoRow(
            icon: Icons.local_offer_outlined,
            label: l10n.tuitionDiscount,
            value: '-${Formatters.money(invoice.discount, locale)}',
          ),
      ],
    );
  }
}
