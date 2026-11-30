import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../bloc/my_payroll_bloc.dart';

/// Màn hình phiếu lương cá nhân (`/teacher/payroll`).
///
/// SECURITY: Dữ liệu lương chỉ giữ trong bộ nhớ của BLoC, không lưu xuống đĩa.
class PayrollPage extends StatelessWidget {
  const PayrollPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = SchoolTime.now();
    return BlocProvider(
      create: (_) => sl<MyPayrollBloc>()..add(MyPayrollRequested(month: now.month, year: now.year)),
      child: const PayrollView(),
    );
  }
}

/// Nội dung màn hình phiếu lương (tách riêng cho widget test).
class PayrollView extends StatelessWidget {
  const PayrollView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<MyPayrollBloc, MyPayrollState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.payrollTitle)),
        body: SafeArea(
          child: BlocBuilder<MyPayrollBloc, MyPayrollState>(
            builder: (context, state) {
              return Column(
                children: [
                  _MonthYearSelector(
                    month: state.month,
                    year: state.year,
                    onChanged: (month, year) =>
                        context.read<MyPayrollBloc>().add(MyPayrollRequested(month: month, year: year)),
                  ),
                  Expanded(
                    child: AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: l10n.payrollEmptyTitle,
                      emptyMessage: l10n.payrollEmptyMessage,
                      emptyIcon: Icons.receipt_long_outlined,
                      onRetry: () =>
                          context.read<MyPayrollBloc>().add(MyPayrollRequested(month: state.month, year: state.year)),
                      onRefresh: () async {
                        final bloc = context.read<MyPayrollBloc>();
                        bloc.add(const MyPayrollRefreshed());
                        await bloc.stream.firstWhere((s) => !s.status.isBusy);
                      },
                      builder: (context) =>
                          _PayrollBody(slip: state.payroll!, employee: state.employee, lastUpdated: state.lastUpdated),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MonthYearSelector extends StatelessWidget {
  const _MonthYearSelector({required this.month, required this.year, required this.onChanged});

  final int month;
  final int year;
  final void Function(int month, int year) onChanged;

  void _step(int delta) {
    final total = (year * 12 + (month - 1)) + delta;
    final nextYear = total ~/ 12;
    final nextMonth = (total % 12) + 1;
    if (nextYear < 2000 || nextYear > 2100) return;
    onChanged(nextMonth, nextYear);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _step(-1),
          ),
          Expanded(
            child: Center(child: Text(l10n.payrollPeriodLabel(month, year), style: theme.textTheme.titleMedium)),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _step(1),
          ),
        ],
      ),
    );
  }
}

class _PayrollBody extends StatelessWidget {
  const _PayrollBody({required this.slip, required this.employee, required this.lastUpdated});

  final PayrollSlip slip;
  final StaffEmployeeInfo? employee;
  final DateTime? lastUpdated;

  String _fmtDays(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final (statusLabel, statusTone) = switch (slip.status) {
      'paid' => (l10n.payrollStatusPaid, StatusTone.success),
      'confirmed' => (l10n.payrollStatusConfirmed, StatusTone.info),
      'reviewed' => (l10n.payrollStatusReviewed, StatusTone.warning),
      _ => (l10n.payrollStatusDraft, StatusTone.neutral),
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        AppCard(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      employee?.fullName.isNotEmpty == true ? employee!.fullName : l10n.payrollNetSalary,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.payrollNetSalary,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Text(
                Formatters.money(slip.netSalary, locale),
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${l10n.payrollWorkDays}: ${l10n.payrollWorkDaysValue(_fmtDays(slip.actualWorkDays), _fmtDays(slip.standardWorkDays))}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.payments_outlined,
                label: l10n.payrollBaseSalary,
                value: Formatters.money(slip.baseSalary, locale),
              ),
              if (slip.overtimePay > 0)
                InfoRow(
                  icon: Icons.more_time_rounded,
                  label: l10n.payrollOvertimePay,
                  value: Formatters.money(slip.overtimePay, locale),
                ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.payrollAllowancesSection),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.workspace_premium_outlined,
                label: l10n.payrollAllowancePosition,
                value: Formatters.money(slip.allowances.position, locale),
              ),
              InfoRow(
                icon: Icons.lunch_dining_outlined,
                label: l10n.payrollAllowanceLunch,
                value: Formatters.money(slip.allowances.lunch, locale),
              ),
              InfoRow(
                icon: Icons.add_circle_outline,
                label: l10n.payrollAllowanceOther,
                value: Formatters.money(slip.allowances.other, locale),
              ),
              const Divider(height: AppSpacing.sm),
              InfoRow(
                icon: Icons.summarize_outlined,
                label: l10n.payrollAllowanceTotal,
                value: Formatters.money(slip.allowances.total, locale),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.payrollDeductionsSection),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.health_and_safety_outlined,
                label: l10n.payrollDeductionInsurance,
                value: Formatters.money(slip.deductions.insurance, locale),
              ),
              InfoRow(
                icon: Icons.account_balance_wallet_outlined,
                label: l10n.payrollDeductionAdvance,
                value: Formatters.money(slip.deductions.advancePayment, locale),
              ),
              InfoRow(
                icon: Icons.remove_circle_outline,
                label: l10n.payrollDeductionOther,
                value: Formatters.money(slip.deductions.other, locale),
              ),
              const Divider(height: AppSpacing.sm),
              InfoRow(
                icon: Icons.summarize_outlined,
                label: l10n.payrollDeductionTotal,
                value: Formatters.money(slip.deductions.total, locale),
              ),
            ],
          ),
        ),
        if (slip.note.isNotEmpty || slip.paymentReference.isNotEmpty || slip.paidAt != null) ...[
          AppSectionHeader(title: l10n.payrollDetailsSection),
          AppCard(
            child: Column(
              children: [
                if (slip.paymentMethod.isNotEmpty)
                  InfoRow(
                    icon: Icons.credit_card_outlined,
                    label: l10n.payrollPaymentMethod,
                    value: slip.paymentMethod == 'cash' ? l10n.payrollMethodCash : l10n.payrollMethodBank,
                  ),
                if (slip.paymentReference.isNotEmpty)
                  InfoRow(icon: Icons.tag_outlined, label: l10n.payrollPaymentRef, value: slip.paymentReference),
                if (slip.paidAt != null)
                  InfoRow(
                    icon: Icons.event_available_outlined,
                    label: l10n.payrollPaidAt,
                    value: Formatters.date(slip.paidAt, locale),
                  ),
                if (slip.note.isNotEmpty) InfoRow(icon: Icons.notes_outlined, label: l10n.commonNote, value: slip.note),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.payrollPrivacyNote,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
