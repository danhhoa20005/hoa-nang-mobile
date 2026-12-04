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
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../bloc/principal_module_drilldown_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet Dinh dưỡng & Kho bếp chỉ đọc (`PR11`: suất ăn, tiến độ giao nhận, đối chiếu & cảnh báo kho).
///
/// Tuyệt đối chỉ đọc — KHÔNG có nút nấu/giao/nhận/chốt ngày bếp.
Future<void> showPrincipalKitchenDrilldownSheet(
  BuildContext context, {
  String? date,
  ExecutiveSummary? initialSummary,
  PrincipalModuleDrilldownBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalModuleDrilldownBloc>();
  activeBloc.add(KitchenDrilldownLoaded(date: date));
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalModuleDrilldownBloc>.value(
      value: activeBloc,
      child: _KitchenDrilldownBody(date: date, initialSummary: initialSummary),
    ),
  );
  if (owned) await activeBloc.close();
}

class _KitchenDrilldownBody extends StatelessWidget {
  const _KitchenDrilldownBody({this.date, this.initialSummary});

  final String? date;
  final ExecutiveSummary? initialSummary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sem = context.semantic;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalModuleDrilldownBloc>();
        final daily = state.dailyServings;
        final recon = state.kitchenReconciliation;
        final inv = state.inventoryAlerts;
        final boarding = initialSummary?.boarding;
        final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
        final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
        final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.prinKitchenDrilldownTitle,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (state.date.isNotEmpty)
                            Text(
                              l10n.prinDateLabel(Formatters.dateKeyDisplay(state.date)),
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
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
                  onRetry: () => bloc.add(KitchenDrilldownLoaded(date: date)),
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.partialFailure != null) ...[
                          AppNoticeBanner(
                            tone: StatusTone.warning,
                            title: l10n.prinKitchenPartialError,
                            message: failureMessage(l10n, state.partialFailure!),
                            actionLabel: l10n.commonRetry,
                            onAction: () => bloc.add(KitchenDrilldownLoaded(date: date)),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (recon != null) ...[
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.prinPlannedMealsStat,
                                value: '${recon.plannedTotal}',
                                accentColor: sem.info,
                              ),
                              HnStatItem(
                                label: l10n.prinCookedMealsStat,
                                value: '${recon.cookedTotal}',
                                accentColor: sem.success,
                              ),
                              HnStatItem(
                                label: l10n.prinReceivedMealsStat,
                                value: '${recon.receivedTotal}',
                                accentColor: recon.hasVariance ? sem.warning : sem.success,
                              ),
                            ],
                          ),
                          if (recon.blockers.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            LucianInlineAlert(
                              tone: LucianAlertTone.warning,
                              icon: Icons.warning_amber_rounded,
                              title: l10n.prinKitchenBlockersTitle(recon.blockers.length),
                              message: recon.blockers.join(' '),
                            ),
                          ],
                        ] else if (daily != null) ...[
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.prinRecommendedServingsStat,
                                value: '${daily.totalRecommendedServings}',
                                accentColor: sem.success,
                              ),
                              HnStatItem(
                                label: l10n.statusPresent,
                                value: '${daily.totalPresent}',
                                accentColor: sem.info,
                              ),
                              HnStatItem(
                                label: l10n.prinUnmarkedShort,
                                value: '${daily.totalUnmarked}',
                                accentColor: sem.warning,
                              ),
                            ],
                          ),
                        ],
                        if (boarding != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          AppCard(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              children: [
                                PrincipalKeyValueRow(label: l10n.prinCurrentMenuLabel, value: boarding.activeMenuName),
                                PrincipalKeyValueRow(
                                  label: l10n.prinFoodAllergyStudentsLabel,
                                  value: l10n.prinCountChildren(boarding.allergyStudentCount),
                                  valueColor: boarding.allergyStudentCount > 0 ? sem.warning : sem.success,
                                ),
                                PrincipalKeyValueRow(
                                  label: l10n.prinSample24hStatusLabel,
                                  value: boarding.isSample24hComplete
                                      ? l10n.prinSample24hComplete
                                      : l10n.prinSample24hIncomplete,
                                  valueColor: boarding.isSample24hComplete ? sem.success : sem.danger,
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (recon != null && recon.rows.isNotEmpty) ...[
                          AppSectionHeader(
                            title: l10n.prinClassMealProgressHeader(recon.rows.length),
                            topPadding: AppSpacing.md,
                          ),
                          HnGroupedCard(
                            children: [
                              for (final row in recon.rows)
                                HnGroupedRow(
                                  title: row.className,
                                  subtitle: l10n.prinMealProgressSubtitle(
                                    row.planned,
                                    '${row.cooked ?? '—'}',
                                    '${row.delivered ?? '—'}',
                                    '${row.received ?? '—'}',
                                  ),
                                  icon: Icons.restaurant_menu_rounded,
                                  tintContainer: row.hasDiscrepancy ? wBg : sBg,
                                  tintForeground: row.hasDiscrepancy ? wFg : sFg,
                                  trailing: AppStatusChip(
                                    label: row.hasDiscrepancy ? l10n.prinVarianceChip : l10n.prinMatchedChip,
                                    tone: row.hasDiscrepancy ? StatusTone.warning : StatusTone.success,
                                    dense: true,
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (recon != null && recon.safety.isNotEmpty) ...[
                          AppSectionHeader(title: l10n.prinMealSafetyHeader, topPadding: AppSpacing.md),
                          HnGroupedCard(
                            children: [
                              for (final s in recon.safety)
                                HnGroupedRow(
                                  title: PrincipalApprovalLabels.mealType(s.mealType),
                                  subtitle: l10n.prinMealSafetySubtitle(s.dishes, s.allergyConflicts),
                                  icon: Icons.verified_user_outlined,
                                  tintContainer: s.ready && s.allergyConflicts == 0 ? sBg : wBg,
                                  tintForeground: s.ready && s.allergyConflicts == 0 ? sFg : wFg,
                                  trailing: AppStatusChip(
                                    label: s.ready ? l10n.prinInspectionPassedChip : l10n.prinIncompleteChip,
                                    tone: s.ready ? StatusTone.success : StatusTone.warning,
                                    dense: true,
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (inv != null) ...[
                          AppSectionHeader(
                            title: l10n.prinInventoryAlertsHeader(inv.totalAlerts),
                            topPadding: AppSpacing.md,
                          ),
                          if (inv.totalAlerts == 0)
                            PrincipalEmptyQueueCard(message: l10n.prinInventoryHealthyEmpty)
                          else
                            HnGroupedCard(
                              children: [
                                for (final e in inv.expiredItems)
                                  HnGroupedRow(
                                    title: l10n.prinExpiredItemTitle(e.ingredientName),
                                    subtitle: l10n.prinQtyUnitExp(e.quantity, e.unit, Formatters.date(e.expiryDate)),
                                    icon: Icons.error_outline_rounded,
                                    tintContainer: dBg,
                                    tintForeground: dFg,
                                    trailing: AppStatusChip(
                                      label: l10n.prinExpiredChip,
                                      tone: StatusTone.danger,
                                      dense: true,
                                    ),
                                  ),
                                for (final e in inv.expiringItems)
                                  HnGroupedRow(
                                    title: l10n.prinExpiringItemTitle(e.ingredientName),
                                    subtitle: l10n.prinQtyUnitExp(e.quantity, e.unit, Formatters.date(e.expiryDate)),
                                    icon: Icons.schedule_rounded,
                                    tintContainer: wBg,
                                    tintForeground: wFg,
                                    trailing: AppStatusChip(
                                      label: l10n.prinExpiringChip,
                                      tone: StatusTone.warning,
                                      dense: true,
                                    ),
                                  ),
                                for (final l in inv.lowStockAlerts)
                                  HnGroupedRow(
                                    title: l10n.prinLowStockItemTitle(l.name),
                                    subtitle: l10n.prinLowStockSubtitle(l.currentStock, l.unit, l.minStockAlert),
                                    icon: Icons.inventory_2_outlined,
                                    tintContainer: wBg,
                                    tintForeground: wFg,
                                    trailing: AppStatusChip(
                                      label: l10n.prinLowStockChip,
                                      tone: StatusTone.warning,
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
