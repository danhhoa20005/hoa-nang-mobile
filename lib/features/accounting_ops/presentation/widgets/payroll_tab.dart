import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Phân mục 1 của Tab Chi & Lương: Bảng lương tháng với chế độ che lương mặc định ([PrivacyMask]).
///
/// SECURITY: Kế toán CHỈ có quyền điều chỉnh nháp (`draft`), chuyển `draft → reviewed`
/// và chi trả `confirmed → paid`. Tuyệt đối KHÔNG hiển thị nút xác nhận (`confirmed` — của Hiệu trưởng).
class PayrollTab extends StatelessWidget {
  const PayrollTab({
    super.key,
    required this.state,
    required this.onToggleReveal,
    required this.onAutoHide,
    required this.onAdjustPayroll,
    required this.onMarkReviewed,
    required this.onMarkPaid,
    this.onTapPayroll,
  });

  final AccountantExpensesState state;
  final VoidCallback onToggleReveal;
  final VoidCallback onAutoHide;
  final ValueChanged<PayrollRecord> onAdjustPayroll;
  final ValueChanged<PayrollRecord> onMarkReviewed;
  final ValueChanged<PayrollRecord> onMarkPaid;
  final ValueChanged<PayrollRecord>? onTapPayroll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = state.payrollSummary;
    final payrolls = summary?.payrolls ?? const <PayrollRecord>[];
    final revealed = state.salaryRevealed;
    final isClosed = state.isPeriodClosed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!revealed) ...[
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.visibility_off_outlined,
            title: 'Số liệu lương đang được bảo vệ',
            message: 'Nhấn "Hiện lương" để đối chiếu tạm thời; hệ thống tự ẩn lại sau khi không thao tác.',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCardHeader(
                title: Text('Tổng quỹ lương ${state.month.displayLabel}', style: theme.textTheme.titleSmall),
                subtitle: Text('${summary?.totalEmployees ?? 0} phiếu lương'),
                trailing: PrivacyRevealButton(
                  revealed: revealed,
                  onToggle: onToggleReveal,
                  onAutoHide: onAutoHide,
                  showLabel: 'Hiện lương',
                  hideLabel: 'Ẩn lương',
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              MoneyRow(
                label: 'Tổng thực lĩnh',
                value: PrivacyMask.money(summary?.totalNet ?? 0, revealed: revealed),
                emphasize: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (payrolls.isEmpty)
          const AppEmptyState(
            title: 'Chưa có bảng lương tháng này',
            message: 'Bộ phận Nhân sự cần lập bảng lương nháp trước khi Kế toán đối soát và chi trả.',
            icon: Icons.payments_outlined,
          )
        else
          for (final record in payrolls) ...[
            _PayrollCard(
              record: record,
              revealed: revealed,
              isPeriodClosed: isClosed,
              onTap: onTapPayroll == null ? null : () => onTapPayroll!(record),
              onAdjust: () => onAdjustPayroll(record),
              onMarkReviewed: () => onMarkReviewed(record),
              onMarkPaid: () => onMarkPaid(record),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _PayrollCard extends StatelessWidget {
  const _PayrollCard({
    required this.record,
    required this.revealed,
    required this.isPeriodClosed,
    required this.onAdjust,
    required this.onMarkReviewed,
    required this.onMarkPaid,
    this.onTap,
  });

  final PayrollRecord record;
  final bool revealed;
  final bool isPeriodClosed;
  final VoidCallback onAdjust;
  final VoidCallback onMarkReviewed;
  final VoidCallback onMarkPaid;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.payrollStatus(record.status);
    final readyForReview =
        record.insuranceConfirmed && record.insuranceBasisNote.isNotEmpty && record.deductionShortfall == 0;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.employeeName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${record.employeeCode}${record.departmentName.isNotEmpty ? ' · ${record.departmentName}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
          ),
          const SizedBox(height: AppSpacing.xs),
          MoneyRow(
            label: 'Lương gộp',
            value: PrivacyMask.money(record.grossSalary, revealed: revealed),
          ),
          MoneyRow(
            label: 'Thực lĩnh',
            value: PrivacyMask.money(record.netSalary, revealed: revealed),
            emphasize: true,
            valueColor: semantic.success,
          ),
          Text(
            'Công: ${record.actualWorkDays}/${record.standardWorkDays} · BHXH: ${record.insuranceConfirmed ? 'Đã xác nhận' : 'Chưa xác nhận'}',
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
          ),
          if (record.status == 'draft' && !readyForReview) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Cần xác nhận BHXH và ghi căn cứ trong mục Điều chỉnh trước khi chuyển chờ HT duyệt.',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning),
            ),
          ],
          if (record.status == 'paid') ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Đã chi ${Formatters.date(record.paidAt)} · ${AccountingStatusHelpers.paymentMethodLabel(record.paymentMethod)}${record.paymentReference.isNotEmpty ? ' (${record.paymentReference})' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ],
          if (record.canEditAdjustments || record.canMarkPaid) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (record.canEditAdjustments)
                  AppButton(
                    label: 'Điều chỉnh & BHXH',
                    icon: Icons.tune_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: isPeriodClosed ? null : onAdjust,
                  ),
                if (record.canMarkReviewed)
                  AppButton(
                    label: 'Chuyển chờ HT duyệt',
                    icon: Icons.send_outlined,
                    variant: AppButtonVariant.tonal,
                    expand: false,
                    onPressed: (isPeriodClosed || !readyForReview) ? null : onMarkReviewed,
                  ),
                if (record.canMarkPaid)
                  AppButton(
                    label: isPeriodClosed ? 'Kỳ đã khóa' : 'Xác nhận chi lương',
                    icon: Icons.payments_outlined,
                    expand: false,
                    onPressed: isPeriodClosed ? null : onMarkPaid,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
