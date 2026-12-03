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
import '../../../../core/widgets/app_states.dart';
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

enum _TuitionFilter { all, unpaid, paid }

class _InvoiceList extends StatefulWidget {
  const _InvoiceList({required this.state});

  final TuitionListState state;

  @override
  State<_InvoiceList> createState() => _InvoiceListState();
}

class _InvoiceListState extends State<_InvoiceList> {
  _TuitionFilter _filter = _TuitionFilter.all;

  List<TuitionInvoice> _filtered(List<TuitionInvoice> invoices) => switch (_filter) {
    _TuitionFilter.all => invoices,
    _TuitionFilter.unpaid => invoices.where((i) => i.isOutstanding).toList(growable: false),
    _TuitionFilter.paid => invoices.where((i) => i.status == 'paid').toList(growable: false),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final state = widget.state;
    final locale = Localizations.localeOf(context).languageCode;
    final hasDue = state.totalRemaining > 0 && state.unpaidCount > 0;
    final unpaidCount = state.invoices.where((inv) => inv.isOutstanding).length;
    final paidCount = state.invoices.where((inv) => inv.status == 'paid').length;
    final visible = _filtered(state.invoices);
    final latest = state.invoices.isNotEmpty ? state.invoices.first : null;
    final mutedBody = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45);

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
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (f, label) in [
                (_TuitionFilter.all, 'Tất cả (${state.invoices.length})'),
                (_TuitionFilter.unpaid, 'Chưa đóng ($unpaidCount)'),
                (_TuitionFilter.paid, 'Đã đóng ($paidCount)'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    label: label,
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        const AppSectionHeader(title: 'Danh sách hóa đơn', topPadding: AppSpacing.sm),
        if (visible.isEmpty)
          AppFilterEmptyState(
            title: 'Không có hóa đơn phù hợp bộ lọc',
            message: 'Thử chọn trạng thái khác hoặc xóa bộ lọc để xem toàn bộ hóa đơn.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: () => setState(() => _filter = _TuitionFilter.all),
          )
        else
          HnGroupedCard(
            children: [
              for (final invoice in visible)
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
                body: _buildBreakdown(context, latest, locale),
              ),
            LucianAccordionItem(
              title: 'Hướng dẫn thanh toán & biên lai',
              subtitle: 'Tra cứu chỉ đọc, đối soát trực tiếp với kế toán',
              body: Text(l10n.tuitionReadOnlyNotice, style: mutedBody),
            ),
            LucianAccordionItem(
              title: 'Lưu ý hạn đóng & biên lai điện tử',
              subtitle: 'Tự động cập nhật sau khi nhà trường xác nhận thu',
              body: Text(
                'Chạm vào từng hóa đơn trong danh sách để xem đầy đủ lịch sử giao dịch, khoản điều chỉnh và biên lai thu tiền chính thức.',
                style: mutedBody,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBreakdown(BuildContext context, TuitionInvoice invoice, String locale) {
    final l10n = context.l10n;
    String money(int v) => Formatters.money(v, locale);
    final rows = <(IconData, String, String)>[
      if (invoice.tuitionBase > 0) (Icons.school_outlined, l10n.tuitionBaseFee, money(invoice.tuitionBase)),
      if (invoice.mealFee > 0) (Icons.restaurant_outlined, l10n.tuitionMealFee, money(invoice.mealFee)),
      if (invoice.busFee > 0) (Icons.directions_bus_outlined, l10n.tuitionBusFee, money(invoice.busFee)),
      if (invoice.extraFee > 0) (Icons.add_circle_outline, l10n.tuitionExtraFee, money(invoice.extraFee)),
      for (final e in invoice.additionalItems) (Icons.receipt_outlined, e.name, money(e.amount)),
      if (invoice.discount > 0) (Icons.local_offer_outlined, l10n.tuitionDiscount, '-${money(invoice.discount)}'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final (icon, label, value) in rows) InfoRow(icon: icon, label: label, value: value)],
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
