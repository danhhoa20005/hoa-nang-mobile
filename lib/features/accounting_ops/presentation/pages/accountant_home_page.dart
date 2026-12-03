import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/accountant_overview_bloc.dart';
import '../widgets/accountant_overview_sections.dart';
import '../widgets/accounting_shared_widgets.dart';

/// Tab 1 (`/accountant/home`) — Tổng quan tài chính theo tháng dành cho Kế toán.
class AccountantHomePage extends StatelessWidget {
  const AccountantHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountantOverviewBloc>()..add(const AccountantOverviewStarted()),
      child: const AccountantHomeView(),
    );
  }
}

/// Nội dung màn Tổng quan tài chính (tách riêng để thuận tiện widget test).
class AccountantHomeView extends StatelessWidget {
  const AccountantHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantOverviewBloc>();
    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(
            actions: [
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                LucianBellButton(
                  unreadCount: 0,
                  tooltip: 'Thông báo',
                  semanticLabel: 'Thông báo tài chính',
                  onTap: () => context.push(NotificationsPaths.forRole(UserRole.accountant)),
                ),
            ],
          ),
          Expanded(
            child: BlocBuilder<AccountantOverviewBloc, AccountantOverviewState>(
              builder: (context, state) {
                return AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(AccountantOverviewStarted(month: state.month)),
                  onRefresh: () async {
                    bloc.add(const AccountantOverviewRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => _OverviewBody(state: state),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewBody extends StatelessWidget {
  const _OverviewBody({required this.state});

  final AccountantOverviewState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantOverviewBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = state.financeReport;
    final summary = state.accountingSummary;

    final totalBilled = finance?.totalAmount ?? summary?.billed ?? 0;
    final totalPaid = finance?.totalPaid ?? summary?.paidToDate ?? 0;
    final totalRemaining = finance?.totalRemaining ?? state.debtReport?.totalDebt ?? 0;
    final totalOutflow = state.totalOutflowAndPayroll;
    final heroTitleColor = isDark ? const Color(0xFFFEF3C7) : const Color(0xFF714908);

    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);

    final shortcutRows = <Widget>[
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        HnGroupedRow(
          title: 'Thông báo tài chính & hệ thống',
          subtitle: 'Xem thông báo duyệt hoàn phí, duyệt chi và nhắc việc',
          icon: Icons.notifications_active_outlined,
          tintContainer: iBg,
          tintForeground: iFg,
          showChevron: true,
          onTap: () => context.push(NotificationsPaths.forRole(UserRole.accountant)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.reports))
        HnGroupedRow(
          title: 'Nhiệm vụ Ban Giám hiệu',
          subtitle: 'Theo dõi và cập nhật tiến độ đầu việc được giao cho phòng Kế toán',
          icon: Icons.assignment_turned_in_outlined,
          tintContainer: pBg,
          tintForeground: pFg,
          showChevron: true,
          onTap: () => context.push(StaffTasksPaths.forRole(UserRole.accountant)),
        ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HnPageHeading(
                eyebrow: 'KẾ TOÁN HỌC PHÍ',
                title: 'Tổng quan tài chính',
                subtitle: 'Theo dõi thu học phí, công nợ, mua sắm & quỹ lương theo từng kỳ.',
              ),
              AccountingMonthSwitcher(
                month: state.month,
                periodInfo: state.periodInfo,
                onChanged: (m) => bloc.add(AccountantOverviewMonthChanged(m)),
              ),
              if (state.isPeriodClosed) PeriodClosedBanner(monthLabel: state.month.displayLabel),
              const SizedBox(height: AppSpacing.sm),
              HnStatusHeroCard(
                tone: HnHeroTone.warm,
                eyebrow: 'TỔNG THỰC THU KỲ NÀY',
                headline: Formatters.money(totalPaid),
                headlineWidget: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: LucianRollingMetric(
                    value: Formatters.money(totalPaid),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 23,
                      height: 1.18,
                      fontWeight: FontWeight.w800,
                      color: heroTitleColor,
                      letterSpacing: -0.45,
                    ),
                  ),
                ),
                subtitle: finance != null
                    ? '${finance.paidCount}/${finance.totalInvoices} hóa đơn thu đủ · ${finance.partialCount} thu một phần'
                    : 'Cân đối thu học phí, công nợ và quỹ chi tiêu tháng',
                badge: AppStatusChip(dense: true, label: 'Kỳ ${state.month.periodKey}', tone: StatusTone.warning),
                mascotAsset: HoaNangKitAssets.mascotWave,
              ),
              const SizedBox(height: AppSpacing.sm),
              AccountantTriageStrip(
                state: state,
                onFindTuition: () => context.go(AppPaths.accountantTuition),
                onOpenCommitments: () => context.go(AppPaths.accountantExpenses),
              ),
              const SizedBox(height: AppSpacing.sm),
              FinanceKpiGrid(
                items: [
                  FinanceKpiItem(
                    label: 'Tổng phải thu',
                    value: Formatters.money(totalBilled),
                    icon: Icons.receipt_long_outlined,
                    tone: StatusTone.primary,
                  ),
                  FinanceKpiItem(
                    label: 'Đã thu học phí',
                    value: Formatters.money(totalPaid),
                    icon: Icons.check_circle_outline_rounded,
                    tone: StatusTone.success,
                  ),
                  FinanceKpiItem(
                    label: 'Công nợ còn lại',
                    value: Formatters.money(totalRemaining),
                    icon: Icons.account_balance_wallet_outlined,
                    tone: totalRemaining > 0 ? StatusTone.danger : StatusTone.neutral,
                  ),
                  FinanceKpiItem(
                    label: 'Tổng chi & Lương',
                    value: Formatters.money(totalOutflow),
                    icon: Icons.payments_outlined,
                    tone: StatusTone.warning,
                  ),
                ],
              ),
              const AppSectionHeader(title: 'Tác vụ kế toán nhanh', topPadding: AppSpacing.md),
              HnQuickTileGrid(
                items: [
                  HnQuickTileItem(
                    label: 'Học phí',
                    icon: Icons.receipt_long_rounded,
                    imageAsset: HoaNangKitAssets.moduleFees,
                    tintContainer: sBg,
                    tintForeground: sFg,
                    onTap: () => context.go(AppPaths.accountantTuition),
                  ),
                  HnQuickTileItem(
                    label: 'Chi & Lương',
                    icon: Icons.payments_rounded,
                    imageAsset: HoaNangKitAssets.moduleCalendar,
                    tintContainer: wBg,
                    tintForeground: wFg,
                    onTap: () => context.go(AppPaths.accountantExpenses),
                  ),
                  HnQuickTileItem(
                    label: 'Sổ quỹ',
                    icon: Icons.account_balance_rounded,
                    imageAsset: HoaNangKitAssets.moduleGrowth,
                    tintContainer: iBg,
                    tintForeground: iFg,
                    onTap: () => context.go(AppPaths.accountantCashbook),
                  ),
                  if (isTenantModuleEnabled(context, TenantModules.timekeeping))
                    HnQuickTileItem(
                      label: 'Chấm công',
                      icon: Icons.fingerprint_rounded,
                      imageAsset: HoaNangKitAssets.moduleAttendance,
                      tintContainer: pBg,
                      tintForeground: pFg,
                      onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.accountant)),
                    ),
                  if (isTenantModuleEnabled(context, TenantModules.hr))
                    HnQuickTileItem(
                      label: 'Lịch làm việc',
                      icon: Icons.calendar_month_rounded,
                      imageAsset: HoaNangKitAssets.moduleSchool,
                      tintContainer: iBg,
                      tintForeground: iFg,
                      onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.accountant)),
                    ),
                  if (isTenantModuleEnabled(context, TenantModules.notifications))
                    HnQuickTileItem(
                      label: 'Thông báo',
                      icon: Icons.notifications_rounded,
                      imageAsset: HoaNangKitAssets.moduleNotifications,
                      tintContainer: wBg,
                      tintForeground: wFg,
                      onTap: () => context.push(NotificationsPaths.forRole(UserRole.accountant)),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AccountantCashflowChartsSection(state: state),
              if (finance != null && finance.byClass.isNotEmpty) ...[
                const AppSectionHeader(title: 'Tỷ lệ thu học phí theo lớp'),
                AccountantClassCollectionCard(byClass: finance.byClass),
              ],
              const AppSectionHeader(title: 'Cam kết mua sắm & Chi trả kỳ'),
              AccountantCommitmentsCard(state: state),
              if (shortcutRows.isNotEmpty) ...[
                const AppSectionHeader(title: 'Lối tắt nhanh'),
                HnGroupedCard(children: shortcutRows),
              ],
              if (state.lastUpdated != null) ...[
                const SizedBox(height: AppSpacing.sm),
                LastUpdatedLabel(time: state.lastUpdated),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
