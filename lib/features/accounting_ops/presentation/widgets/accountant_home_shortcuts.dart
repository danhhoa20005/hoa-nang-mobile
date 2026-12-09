import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/accounting_period.dart';
import 'accountant_alerts_sheet.dart';
import 'accountant_pending_tx_sheet.dart';
import 'accountant_quick_report_sheet.dart';

/// Khối điều hành nhanh & tác vụ kế toán nhanh cho màn hình Tổng quan Kế toán (`AC01`).
class AccountantHomeQuickSections extends StatelessWidget {
  const AccountantHomeQuickSections({super.key, required this.month});

  final AccountingMonth month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    final drilldownRows = <Widget>[
      HnGroupedRow(
        title: l10n.acctPendingTxTitle,
        subtitle: l10n.acctPendingTxSubtitle,
        icon: Icons.pending_actions_rounded,
        imageAsset: HoaNangKitAssets.moduleFees,
        tintContainer: wBg,
        tintForeground: wFg,
        showChevron: true,
        onTap: () => showAccountantPendingTransactionsSheet(context, month: month),
      ),
      HnGroupedRow(
        title: l10n.acctAlertsTitle,
        subtitle: l10n.acctAlertsSubtitle,
        icon: Icons.warning_amber_rounded,
        imageAsset: HoaNangKitAssets.moduleAllergyAlert,
        tintContainer: dBg,
        tintForeground: dFg,
        showChevron: true,
        onTap: () => showAccountantFinancialAlertsSheet(context, month: month),
      ),
      HnGroupedRow(
        title: l10n.acctQuickReportTitle,
        subtitle: l10n.acctQuickReportSubtitle,
        icon: Icons.bar_chart_rounded,
        imageAsset: HoaNangKitAssets.moduleAnalytics,
        tintContainer: iBg,
        tintForeground: iFg,
        showChevron: true,
        onTap: () => showAccountantQuickReportSheet(context, month: month),
      ),
      HnGroupedRow(
        title: l10n.acctStudentTuitionLookupTitle,
        subtitle: l10n.acctStudentTuitionLookupSubtitle,
        icon: Icons.person_search_outlined,
        imageAsset: HoaNangKitAssets.moduleProfile,
        tintContainer: sBg,
        tintForeground: sFg,
        showChevron: true,
        onTap: () => context.go(AppPaths.accountantTuition),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.acctSectionControlQuick, topPadding: AppSpacing.md),
        HnGroupedCard(children: drilldownRows),
        AppSectionHeader(title: l10n.acctSectionQuickActions, topPadding: AppSpacing.md),
        HnQuickTileGrid(
          items: [
            HnQuickTileItem(
              label: l10n.acctQuickTileTuition,
              icon: Icons.receipt_long_rounded,
              imageAsset: HoaNangKitAssets.moduleFees,
              tintContainer: sBg,
              tintForeground: sFg,
              onTap: () => context.go(AppPaths.accountantTuition),
            ),
            HnQuickTileItem(
              label: l10n.acctQuickTileExpensesPayroll,
              icon: Icons.payments_rounded,
              imageAsset: HoaNangKitAssets.modulePayroll,
              tintContainer: wBg,
              tintForeground: wFg,
              onTap: () => context.go(AppPaths.accountantExpenses),
            ),
            HnQuickTileItem(
              label: l10n.acctQuickTileCashbook,
              icon: Icons.account_balance_rounded,
              imageAsset: HoaNangKitAssets.moduleAnalytics,
              tintContainer: iBg,
              tintForeground: iFg,
              onTap: () => context.go(AppPaths.accountantCashbook),
            ),
            if (isTenantModuleEnabled(context, TenantModules.timekeeping))
              HnQuickTileItem(
                label: l10n.acctQuickTileTimekeeping,
                icon: Icons.fingerprint_rounded,
                imageAsset: HoaNangKitAssets.moduleTimekeeping,
                tintContainer: pBg,
                tintForeground: pFg,
                onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.accountant)),
              ),
            if (isTenantModuleEnabled(context, TenantModules.hr))
              HnQuickTileItem(
                label: l10n.acctQuickTileWorkSchedule,
                icon: Icons.calendar_month_rounded,
                imageAsset: HoaNangKitAssets.moduleCalendar,
                tintContainer: iBg,
                tintForeground: iFg,
                onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.accountant)),
              ),
            if (isTenantModuleEnabled(context, TenantModules.notifications))
              HnQuickTileItem(
                label: l10n.acctNotifications,
                icon: Icons.notifications_rounded,
                imageAsset: HoaNangKitAssets.moduleNotifications,
                tintContainer: wBg,
                tintForeground: wFg,
                onTap: () => context.push(NotificationsPaths.forRole(UserRole.accountant)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Khối lối tắt nhanh (thông báo & nhiệm vụ BGH) ở cuối màn hình Tổng quan Kế toán.
class AccountantHomeShortcutsSection extends StatelessWidget {
  const AccountantHomeShortcutsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    final shortcutRows = <Widget>[
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        HnGroupedRow(
          title: l10n.acctFinanceSystemNotifsTitle,
          subtitle: l10n.acctFinanceSystemNotifsSubtitle,
          icon: Icons.notifications_active_outlined,
          imageAsset: HoaNangKitAssets.moduleNotifications,
          tintContainer: iBg,
          tintForeground: iFg,
          showChevron: true,
          onTap: () => context.push(NotificationsPaths.forRole(UserRole.accountant)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.reports))
        HnGroupedRow(
          title: l10n.acctBoardTasksTitle,
          subtitle: l10n.acctBoardTasksSubtitle,
          icon: Icons.assignment_turned_in_outlined,
          imageAsset: HoaNangKitAssets.moduleTasks,
          tintContainer: pBg,
          tintForeground: pFg,
          showChevron: true,
          onTap: () => context.push(StaffTasksPaths.forRole(UserRole.accountant)),
        ),
    ];

    if (shortcutRows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.acctSectionQuickLinks),
        HnGroupedCard(children: shortcutRows),
      ],
    );
  }
}
