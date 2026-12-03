import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import '../widgets/accounting_shared_widgets.dart';
import '../widgets/accounting_write_recovery_banner.dart';
import '../widgets/tuition_bulk_sheet.dart';
import '../widgets/tuition_debts_schedules_tab.dart';
import '../widgets/tuition_fee_schedule_sheet.dart';
import '../widgets/tuition_invoices_tab.dart';
import '../widgets/tuition_payment_sheets.dart';
import '../widgets/tuition_receipt_sheet.dart';
import '../widgets/tuition_refund_sheets.dart';
import '../widgets/tuition_refunds_tab.dart';

/// Tab 2 (`/accountant/tuition`) — Quản lý Học phí, Thu tiền, Công nợ, Biểu phí & Hoàn phí.
class AccountantTuitionPage extends StatelessWidget {
  const AccountantTuitionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountantTuitionBloc>()..add(const AccountantTuitionStarted()),
      child: const AccountantTuitionView(),
    );
  }
}

/// Nội dung màn hình Học phí & Thu tiền (tách riêng khỏi DI để thuận tiện widget test).
class AccountantTuitionView extends StatefulWidget {
  const AccountantTuitionView({super.key});

  @override
  State<AccountantTuitionView> createState() => _AccountantTuitionViewState();
}

class _AccountantTuitionViewState extends State<AccountantTuitionView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleInvoiceActions(BuildContext context, AccountantTuitionState state, AccountantInvoice inv) async {
    final bloc = context.read<AccountantTuitionBloc>();
    final choice = await showInvoiceActionsSheet(context, invoice: inv, isPeriodClosed: state.isPeriodClosed);
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case InvoiceActionChoice.collect:
        final input = await showRecordPaymentSheet(context, invoice: inv);
        if (input != null && context.mounted) bloc.add(AccountantTuitionPaymentRecorded(input));
      case InvoiceActionChoice.adjust:
        final input = await showAdjustInvoiceSheet(context, invoice: inv);
        if (input != null && context.mounted) bloc.add(AccountantTuitionAdjusted(input));
      case InvoiceActionChoice.receipt:
        await showInvoiceReceiptSheet(context, bloc: bloc, invoice: inv);
    }
  }

  Future<void> _handleRemindDebts(BuildContext context, AccountantTuitionState state, bool overdueOnly) async {
    final ok = await showAppConfirmDialog(
      context,
      title: overdueOnly ? 'Nhắc học phí quá hạn' : 'Nhắc đóng học phí',
      message: overdueOnly
          ? 'Gửi thông báo nhắc phụ huynh các hóa đơn đã quá hạn trong kỳ ${state.month.periodKey}?'
          : 'Gửi thông báo nhắc phụ huynh tất cả hóa đơn còn nợ trong kỳ ${state.month.periodKey}?',
      confirmLabel: 'Gửi thông báo',
      icon: Icons.notifications_active_outlined,
    );
    if (ok && context.mounted) {
      context.read<AccountantTuitionBloc>().add(AccountantTuitionDebtReminded(overdueOnly: overdueOnly));
    }
  }

  Future<void> _handleSaveSchedule(
    BuildContext context,
    AccountantTuitionState state,
    FeeScheduleEntry? initial,
  ) async {
    final input = await showFeeScheduleSheet(
      context,
      month: state.month,
      classrooms: state.classrooms,
      initial: initial,
    );
    if (input != null && context.mounted) {
      context.read<AccountantTuitionBloc>().add(AccountantTuitionFeeScheduleSaved(input));
    }
  }

  Future<void> _handleDeleteSchedule(BuildContext context, FeeScheduleEntry schedule) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Xóa biểu phí mẫu?',
      message: 'Xóa biểu phí ${schedule.scopeLabel} kỳ ${schedule.period}. Hóa đơn đã lập sẽ không bị ảnh hưởng.',
      confirmLabel: 'Xóa biểu phí',
      destructive: true,
    );
    if (ok && context.mounted) {
      context.read<AccountantTuitionBloc>().add(AccountantTuitionFeeScheduleDeleted(schedule.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantTuitionBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: Column(
        children: [
          const HnManagementTopBar(title: 'Học phí & Thu tiền', showBrandLogo: false),
          Expanded(
            child: BlocConsumer<AccountantTuitionBloc, AccountantTuitionState>(
              listenWhen: (a, b) =>
                  (b.submitStatus == SubmitStatus.success &&
                      b.feedbackMessage != null &&
                      a.feedbackMessage != b.feedbackMessage) ||
                  (b.submitStatus == SubmitStatus.failure &&
                      b.submitFailure != null &&
                      a.submitFailure != b.submitFailure),
              listener: (context, state) {
                if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
                  showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
                } else if (state.submitFailure != null && !isAccountingWriteRecoveryFailure(state.submitFailure)) {
                  showLucianPopupToast(
                    context,
                    message: failureMessage(l10n, state.submitFailure!),
                    tone: LucianToastTone.error,
                  );
                }
              },
              builder: (context, state) {
                return AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(AccountantTuitionStarted(month: state.month)),
                  onRefresh: () async {
                    bloc.add(const AccountantTuitionRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs + 2, gutter, AppSpacing.xl),
                        children: [
                          if (state.writeRecoveryFailure != null)
                            AccountingWriteRecoveryBanner(
                              failure: state.writeRecoveryFailure,
                              onReload: () => bloc.add(const AccountantTuitionRefreshed()),
                            ),
                          AccountingMonthSwitcher(
                            month: state.month,
                            periodInfo: state.periodInfo,
                            onChanged: (m) => bloc.add(AccountantTuitionMonthChanged(m)),
                          ),
                          if (state.isPeriodClosed) PeriodClosedBanner(monthLabel: state.month.displayLabel),
                          const SizedBox(height: AppSpacing.sm),
                          HnStatStrip(
                            items: [
                              HnStatItem(label: 'Hóa đơn', value: '${state.invoices.length}', accentColor: sem.info),
                              HnStatItem(
                                label: 'Còn nợ',
                                value: '${state.debtReport?.totalInvoices ?? 0}',
                                accentColor: (state.debtReport?.totalInvoices ?? 0) > 0 ? sem.danger : sem.success,
                              ),
                              HnStatItem(
                                label: 'Hoàn phí',
                                value: '${state.refundRequests.length}',
                                accentColor: sem.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          HnSegmentedTabs<TuitionSegment>(
                            selected: state.segment,
                            onChanged: (seg) => bloc.add(AccountantTuitionSegmentChanged(seg)),
                            options: const [
                              HnSegmentOption(value: TuitionSegment.invoices, label: 'Hóa đơn'),
                              HnSegmentOption(value: TuitionSegment.debtsSchedules, label: 'Công nợ · Phí'),
                              HnSegmentOption(value: TuitionSegment.refunds, label: 'Hoàn phí'),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          switch (state.segment) {
                            TuitionSegment.invoices => TuitionInvoicesTab(
                              state: state,
                              searchController: _searchCtrl,
                              onClassroomChanged: (id) => bloc.add(AccountantTuitionClassroomChanged(id)),
                              onStatusChanged: (st) => bloc.add(AccountantTuitionStatusFilterChanged(st)),
                              onSearchChanged: (q) => bloc.add(AccountantTuitionSearchChanged(q)),
                              onClearFilters: () {
                                _searchCtrl.clear();
                                bloc.add(const AccountantTuitionRefreshed(clearFilters: true));
                              },
                              onOpenBulkCreate: () => showBulkTuitionSheet(
                                context,
                                bloc: bloc,
                                month: state.month,
                                classrooms: state.classrooms,
                              ),
                              onOpenInvoiceActions: (inv) => _handleInvoiceActions(context, state, inv),
                            ),
                            TuitionSegment.debtsSchedules => TuitionDebtsSchedulesTab(
                              state: state,
                              onRemindDebts: (overdueOnly) => _handleRemindDebts(context, state, overdueOnly),
                              onAddOrEditSchedule: (sched) => _handleSaveSchedule(context, state, sched),
                              onDeleteSchedule: (sched) => _handleDeleteSchedule(context, sched),
                              onCollectDebt: (inv) => _handleInvoiceActions(context, state, inv),
                            ),
                            TuitionSegment.refunds => TuitionRefundsTab(
                              state: state,
                              onCreateRefund: () async {
                                final input = await showCreateRefundSheet(
                                  context,
                                  refundableInvoices: state.refundableInvoices,
                                );
                                if (input != null && context.mounted) bloc.add(AccountantTuitionRefundCreated(input));
                              },
                              onPayRefund: (refund) async {
                                final input = await showPayRefundSheet(context, refund: refund);
                                if (input != null && context.mounted) bloc.add(AccountantTuitionRefundPaid(input));
                              },
                            ),
                          },
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
