import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet chi tiết phiếu lương nhân sự (`AC08`), tôn trọng [PrivacyMask]
/// và chỉ hiển thị các nút chuyển trạng thái thuộc quyền Kế toán (KHÔNG có duyệt `confirmed`).
Future<void> showAccountantPayrollDetailSheet(
  BuildContext context, {
  required PayrollRecord record,
  required bool salaryRevealed,
  required bool isPeriodClosed,
  VoidCallback? onAdjust,
  VoidCallback? onMarkReviewed,
  VoidCallback? onMarkPaid,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _PayrollDetailSheetBody(
      record: record,
      initialRevealed: salaryRevealed,
      isPeriodClosed: isPeriodClosed,
      onAdjust: onAdjust,
      onMarkReviewed: onMarkReviewed,
      onMarkPaid: onMarkPaid,
    ),
  );
}

class _PayrollDetailSheetBody extends StatefulWidget {
  const _PayrollDetailSheetBody({
    required this.record,
    required this.initialRevealed,
    required this.isPeriodClosed,
    this.onAdjust,
    this.onMarkReviewed,
    this.onMarkPaid,
  });

  final PayrollRecord record;
  final bool initialRevealed;
  final bool isPeriodClosed;
  final VoidCallback? onAdjust;
  final VoidCallback? onMarkReviewed;
  final VoidCallback? onMarkPaid;

  @override
  State<_PayrollDetailSheetBody> createState() => _PayrollDetailSheetBodyState();
}

class _PayrollDetailSheetBodyState extends State<_PayrollDetailSheetBody> {
  late bool _revealed = widget.initialRevealed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final r = widget.record;
    final (statusLabel, statusTone, statusIcon) = AccountingStatusHelpers.payrollStatus(r.status);
    final readyForReview = r.insuranceConfirmed && r.insuranceBasisNote.isNotEmpty && r.deductionShortfall == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCardHeader(
              title: Text(r.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              subtitle: Text(
                '${r.employeeCode}${r.departmentName.isNotEmpty ? ' · ${r.departmentName}' : ''} · Lương ${r.month}/${r.year}',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              ),
              trailing: AppStatusChip(dense: true, label: statusLabel, tone: statusTone, icon: statusIcon),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: PrivacyRevealButton(
                revealed: _revealed,
                onToggle: () => setState(() => _revealed = !_revealed),
                onAutoHide: () {
                  if (mounted && _revealed) setState(() => _revealed = false);
                },
                showLabel: 'Hiện lương',
                hideLabel: 'Ẩn lương',
              ),
            ),
            if (r.deductionShortfall > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              LucianInlineAlert(
                tone: LucianAlertTone.warning,
                icon: Icons.warning_amber_rounded,
                title: 'Thiếu hụt khấu trừ',
                message:
                    'Phiếu lương còn thiếu hụt khấu trừ ${PrivacyMask.money(r.deductionShortfall, revealed: _revealed)}. Cần kiểm tra trước khi chuyển duyệt.',
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            _PayrollBreakdownCard(record: r, revealed: _revealed),
            if (r.canEditAdjustments || r.canMarkReviewed || r.canMarkPaid) ...[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (r.canEditAdjustments && widget.onAdjust != null)
                    AppButton(
                      label: 'Điều chỉnh & BHXH',
                      icon: Icons.tune_rounded,
                      variant: AppButtonVariant.outlined,
                      expand: false,
                      onPressed: widget.isPeriodClosed
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.onAdjust!();
                            },
                    ),
                  if (r.canMarkReviewed && widget.onMarkReviewed != null)
                    AppButton(
                      label: 'Chuyển chờ HT duyệt',
                      icon: Icons.send_outlined,
                      variant: AppButtonVariant.tonal,
                      expand: false,
                      onPressed: (widget.isPeriodClosed || !readyForReview)
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.onMarkReviewed!();
                            },
                    ),
                  if (r.canMarkPaid && widget.onMarkPaid != null)
                    AppButton(
                      label: widget.isPeriodClosed ? 'Kỳ đã khóa' : 'Xác nhận chi lương',
                      icon: Icons.payments_outlined,
                      expand: false,
                      onPressed: widget.isPeriodClosed
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.onMarkPaid!();
                            },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PayrollBreakdownCard extends StatelessWidget {
  const _PayrollBreakdownCard({required this.record, required this.revealed});

  final PayrollRecord record;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final r = record;

    return AppCard(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Công & Thu nhập', style: theme.textTheme.titleSmall),
          const Divider(height: AppSpacing.md),
          InfoRow(
            icon: Icons.calendar_month_outlined,
            label: 'Ngày công',
            value:
                '${r.actualWorkDays}/${r.standardWorkDays} (Nghỉ phép: ${r.paidLeaveDays}, Không lương: ${r.unpaidLeaveDays})',
          ),
          MoneyRow(
            label: 'Lương cơ bản',
            value: PrivacyMask.money(r.baseSalary, revealed: revealed),
          ),
          MoneyRow(
            label: 'Phụ cấp chức vụ',
            value: PrivacyMask.money(r.positionAllowance, revealed: revealed),
          ),
          MoneyRow(
            label: 'Phụ cấp ăn trưa',
            value: PrivacyMask.money(r.lunchAllowance, revealed: revealed),
          ),
          MoneyRow(
            label: 'Phụ cấp khác',
            value: PrivacyMask.money(r.otherAllowance, revealed: revealed),
          ),
          MoneyRow(
            label: 'Tăng ca (${r.overtimeMinutes} phút)',
            value: PrivacyMask.money(r.overtimePay, revealed: revealed),
          ),
          MoneyRow(
            label: 'Lương gộp (Gross)',
            value: PrivacyMask.money(r.grossSalary, revealed: revealed),
            emphasize: true,
          ),
          const Divider(height: AppSpacing.md),
          Text('Khấu trừ & Bảo hiểm', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xxs),
          MoneyRow(
            label: 'Khấu trừ BHXH',
            value: PrivacyMask.money(r.insuranceDeduction, revealed: revealed),
          ),
          MoneyRow(
            label: 'Tạm ứng',
            value: PrivacyMask.money(r.advancePayment, revealed: revealed),
          ),
          MoneyRow(
            label: 'Khấu trừ khác',
            value: PrivacyMask.money(r.otherDeduction, revealed: revealed),
          ),
          if (r.deductionShortfall > 0)
            MoneyRow(
              label: 'Thiếu hụt khấu trừ',
              value: PrivacyMask.money(r.deductionShortfall, revealed: revealed),
              valueColor: semantic.warning,
            ),
          InfoRow(
            icon: Icons.verified_user_outlined,
            label: 'Căn cứ BHXH',
            value: r.insuranceBasisNote.isEmpty
                ? (r.insuranceConfirmed ? 'Đã xác nhận' : 'Chưa xác nhận')
                : r.insuranceBasisNote,
          ),
          const Divider(height: AppSpacing.md),
          MoneyRow(
            label: 'Thực lĩnh (Net)',
            value: PrivacyMask.money(r.netSalary, revealed: revealed),
            emphasize: true,
            valueColor: semantic.success,
          ),
          if (r.paidAt != null)
            InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Chi trả lúc',
              value:
                  '${Formatters.dateTime(r.paidAt)} · ${AccountingStatusHelpers.paymentMethodLabel(r.paymentMethod)}'
                  '${r.paymentReference.isNotEmpty ? ' (${r.paymentReference})' : ''}',
            ),
          if (r.note.isNotEmpty) InfoRow(icon: Icons.notes_rounded, label: 'Ghi chú', value: r.note),
        ],
      ),
    );
  }
}
