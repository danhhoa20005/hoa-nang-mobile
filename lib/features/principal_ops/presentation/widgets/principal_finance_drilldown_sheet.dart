import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../bloc/principal_module_drilldown_bloc.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet Tài chính tổng hợp chỉ đọc (`PR10`: `GET /reports/accounting-summary` + `GET /finance/debts`).
///
/// SECURITY: Ẩn hoàn toàn với Phó Hiệu trưởng (`isVicePrincipal == true`) và tuyệt đối không hiển thị lương cá nhân.
Future<void> showPrincipalFinanceDrilldownSheet(
  BuildContext context, {
  required bool isVicePrincipal,
  String? month,
  PrincipalModuleDrilldownBloc? bloc,
}) async {
  if (isVicePrincipal) return;
  final now = SchoolTime.now();
  final targetMonth = (month != null && month.isNotEmpty)
      ? month
      : '${now.year}-${now.month.toString().padLeft(2, '0')}';
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalModuleDrilldownBloc>();
  activeBloc.add(FinanceDrilldownLoaded(month: targetMonth, isVicePrincipal: false));
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalModuleDrilldownBloc>.value(
      value: activeBloc,
      child: _FinanceDrilldownBody(initialMonth: targetMonth),
    ),
  );
  if (owned) await activeBloc.close();
}

class _FinanceDrilldownBody extends StatelessWidget {
  const _FinanceDrilldownBody({required this.initialMonth});

  final String initialMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sem = context.semantic;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalModuleDrilldownBloc>();
        final activeMonth = state.month.isNotEmpty ? state.month : initialMonth;
        final acc = state.accountingSummary;
        final debts = state.financeDebts;
        final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
        final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.prinFinDrilldownTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(FinanceDrilldownLoaded(month: activeMonth, isVicePrincipal: false)),
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PrincipalMonthSelector(
                          month: activeMonth,
                          onChanged: (m) => bloc.add(FinanceDrilldownLoaded(month: m, isVicePrincipal: false)),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (state.partialFailure != null) ...[
                          AppNoticeBanner(
                            tone: StatusTone.warning,
                            title: l10n.prinFinPartialError,
                            message: failureMessage(l10n, state.partialFailure!),
                            actionLabel: l10n.commonRetry,
                            onAction: () =>
                                bloc.add(FinanceDrilldownLoaded(month: activeMonth, isVicePrincipal: false)),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (acc != null) ...[
                          PrincipalKpiGrid(
                            items: [
                              PrincipalKpiData(
                                label: l10n.prinCollectedThisPeriod,
                                value: Formatters.money(acc.paidToDate),
                                subtitle: l10n.prinTotalBilledSubtitle(Formatters.money(acc.billed)),
                                icon: Icons.payments_rounded,
                                tone: StatusTone.success,
                              ),
                              PrincipalKpiData(
                                label: l10n.prinRemainingReceivable,
                                value: Formatters.money(acc.remaining),
                                subtitle: l10n.prinOverdueAmountSubtitle(Formatters.money(acc.overdue)),
                                icon: Icons.account_balance_wallet_outlined,
                                tone: acc.overdue > 0 ? StatusTone.danger : StatusTone.warning,
                              ),
                            ],
                          ),
                          if (acc.byClass.isNotEmpty) ...[
                            AppSectionHeader(
                              title: l10n.prinTuitionByClassHeader(acc.byClass.length),
                              topPadding: AppSpacing.md,
                            ),
                            AppCard(
                              child: Column(
                                children: [
                                  for (var i = 0; i < acc.byClass.length; i++) ...[
                                    if (i > 0) const Divider(height: AppSpacing.sm),
                                    PrincipalKeyValueRow(
                                      label: l10n.prinClassInvoiceCount(
                                        acc.byClass[i].className,
                                        acc.byClass[i].invoices,
                                      ),
                                      value:
                                          '${Formatters.money(acc.byClass[i].paidToDate)} / ${Formatters.money(acc.byClass[i].billed)}',
                                      valueColor: acc.byClass[i].remaining > 0 ? sem.warning : sem.success,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                        if (debts != null) ...[
                          AppSectionHeader(
                            title: l10n.prinTuitionDebtsHeader(debts.totalInvoices),
                            topPadding: AppSpacing.md,
                          ),
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.prinDebtInvoicesStat,
                                value: '${debts.totalInvoices}',
                                accentColor: sem.warning,
                              ),
                              HnStatItem(
                                label: l10n.prinTotalDebtStat,
                                value: Formatters.money(debts.totalDebt),
                                accentColor: sem.info,
                              ),
                              HnStatItem(
                                label: l10n.prinFilterOverdue,
                                value: Formatters.money(debts.overdueDebt),
                                accentColor: debts.overdueDebt > 0 ? sem.danger : sem.success,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          if (debts.items.isEmpty)
                            PrincipalEmptyQueueCard(message: l10n.prinNoDebtInvoices)
                          else
                            HnGroupedCard(
                              children: [
                                for (final item in debts.items.take(30))
                                  HnGroupedRow(
                                    title: '${item.studentName} · ${item.className}',
                                    subtitle: item.dueDate != null
                                        ? l10n.prinPeriodDueDate(item.period, Formatters.date(item.dueDate))
                                        : l10n.prinPeriodLabel(item.period),
                                    icon: Icons.receipt_long_outlined,
                                    tintContainer: item.overdue ? dBg : wBg,
                                    tintForeground: item.overdue ? dFg : wFg,
                                    trailing: AppStatusChip(
                                      label: Formatters.money(item.remainingAmount),
                                      tone: item.overdue ? StatusTone.danger : StatusTone.warning,
                                      dense: true,
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
