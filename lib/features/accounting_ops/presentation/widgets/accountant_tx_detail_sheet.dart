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
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet Chi tiết giao dịch (`AC06`) khi chạm vào mục chờ xử lý (`AC05`),
/// thẻ hoàn phí (`AC02`) hoặc bút toán sổ quỹ (`AC09`).
///
/// SECURITY: Không có nút phê duyệt (`approved` / `confirmed` — thuộc Ban Giám hiệu).
/// Với bảng lương luôn tôn trọng [PrivacyMask].
Future<void> showAccountantTransactionDetailSheet(
  BuildContext context, {
  required AccountantTransactionItem item,
  required bool isPeriodClosed,
  String? primaryActionLabel,
  VoidCallback? onPrimaryAction,
  bool initialSalaryRevealed = false,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _TransactionDetailBody(
      item: item,
      isPeriodClosed: isPeriodClosed,
      primaryActionLabel: primaryActionLabel,
      onPrimaryAction: onPrimaryAction,
      initialSalaryRevealed: initialSalaryRevealed,
    ),
  );
}

/// Tạo [AccountantTransactionItem] từ 1 bút toán sổ quỹ (`AC09` -> `AC06`).
AccountantTransactionItem transactionItemFromCashbook(CashbookLedgerEntry entry) => AccountantTransactionItem(
  id: 'cashbook:${entry.source}:${entry.id}',
  kind: AccountantTxKind.cashbookEntry,
  title: AccountingStatusHelpers.cashbookSourceLabel(entry.source),
  counterparty: entry.party,
  amount: entry.amount,
  statusCode: entry.issue.isNotEmpty ? 'needs_review' : 'recorded',
  code: entry.id,
  period: entry.period,
  method: entry.method,
  documentNumber: entry.documentNumber,
  transactionRef: entry.reference,
  issueWarning: entry.issue,
  date: entry.paidAt,
  isInflow: entry.isInflow,
  cashbookEntry: entry,
);

/// Tạo [AccountantTransactionItem] từ 1 yêu cầu hoàn học phí (`AC02` -> `AC06`).
AccountantTransactionItem transactionItemFromRefund(TuitionRefundEntry refund) => AccountantTransactionItem(
  id: 'refund:${refund.id}',
  kind: AccountantTxKind.refund,
  title: 'Yêu cầu hoàn học phí',
  counterparty: refund.studentName.isEmpty
      ? 'Hóa đơn #${refund.invoiceId}'
      : '${refund.studentName}${refund.className.isNotEmpty ? ' · ${refund.className}' : ''}',
  amount: refund.amount,
  statusCode: refund.status,
  code: refund.invoiceId,
  period: refund.period,
  note: refund.reason,
  date: refund.paidAt ?? refund.reviewedAt ?? refund.createdAt,
  refund: refund,
);

class _TransactionDetailBody extends StatefulWidget {
  const _TransactionDetailBody({
    required this.item,
    required this.isPeriodClosed,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.initialSalaryRevealed = false,
  });

  final AccountantTransactionItem item;
  final bool isPeriodClosed;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final bool initialSalaryRevealed;

  @override
  State<_TransactionDetailBody> createState() => _TransactionDetailBodyState();
}

class _TransactionDetailBodyState extends State<_TransactionDetailBody> {
  late bool _revealed = widget.initialSalaryRevealed;

  bool get _isPayroll => widget.item.kind == AccountantTxKind.payroll;

  (String, StatusTone, IconData) _resolveStatus() {
    final item = widget.item;
    return switch (item.kind) {
      AccountantTxKind.refund ||
      AccountantTxKind.operatingRequest => AccountingStatusHelpers.requestStatus(item.statusCode),
      AccountantTxKind.payroll => AccountingStatusHelpers.payrollStatus(item.statusCode),
      AccountantTxKind.purchaseOrder => ('Đã giao · Chờ chi', StatusTone.info, Icons.local_shipping_outlined),
      AccountantTxKind.cashbookEntry =>
        item.issueWarning.isNotEmpty
            ? ('Cần rà chứng từ', StatusTone.warning, Icons.fact_check_outlined)
            : ('Đã ghi sổ quỹ', StatusTone.success, Icons.check_circle_outline_rounded),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final item = widget.item;
    final (statusLabel, statusTone, statusIcon) = _resolveStatus();
    final formattedAmount = _isPayroll
        ? PrivacyMask.money(item.amount, revealed: _revealed)
        : '${item.isInflow ? '+' : ''}${Formatters.money(item.amount)}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCardHeader(
              title: Text(item.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              subtitle: Text(item.counterparty, style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted)),
              trailing: AppStatusChip(dense: true, label: statusLabel, tone: statusTone, icon: statusIcon),
            ),
            if (item.issueWarning.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              LucianInlineAlert(
                tone: LucianAlertTone.warning,
                icon: Icons.warning_amber_rounded,
                title: 'Cảnh báo chứng từ / đối soát',
                message: item.issueWarning,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              color: theme.colorScheme.surfaceContainerLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: MoneyRow(
                          label: item.isInflow ? 'Số tiền thu' : 'Số tiền giao dịch',
                          value: formattedAmount,
                          emphasize: true,
                          valueColor: item.isInflow ? semantic.success : semantic.danger,
                        ),
                      ),
                      if (_isPayroll)
                        PrivacyRevealButton(
                          revealed: _revealed,
                          onToggle: () => setState(() => _revealed = !_revealed),
                          onAutoHide: () {
                            if (mounted && _revealed) setState(() => _revealed = false);
                          },
                          showLabel: 'Hiện',
                          hideLabel: 'Ẩn',
                        ),
                    ],
                  ),
                  const Divider(height: AppSpacing.md),
                  InfoRow(icon: Icons.person_outline_rounded, label: 'Đối tượng', value: item.counterparty),
                  if (item.code.isNotEmpty)
                    InfoRow(icon: Icons.qr_code_2_rounded, label: 'Mã tham chiếu', value: item.code),
                  if (item.period.isNotEmpty)
                    InfoRow(icon: Icons.calendar_today_outlined, label: 'Kỳ', value: item.period),
                  if (item.date != null)
                    InfoRow(icon: Icons.schedule_rounded, label: 'Thời gian', value: Formatters.dateTime(item.date)),
                  if (item.method.isNotEmpty)
                    InfoRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Phương thức',
                      value: AccountingStatusHelpers.paymentMethodLabel(item.method),
                    ),
                  InfoRow(
                    icon: Icons.description_outlined,
                    label: 'Số chứng từ',
                    value: item.documentNumber.isEmpty ? 'Chưa ghi nhận' : item.documentNumber,
                  ),
                  InfoRow(
                    icon: Icons.tag_rounded,
                    label: 'Mã giao dịch (Ref)',
                    value: item.transactionRef.isEmpty ? 'Chưa ghi nhận' : item.transactionRef,
                  ),
                  if (item.note.isNotEmpty) InfoRow(icon: Icons.notes_rounded, label: 'Diễn giải', value: item.note),
                  if (item.refund != null && item.refund!.reviewedByName.isNotEmpty)
                    InfoRow(
                      icon: Icons.verified_user_outlined,
                      label: 'Người phê duyệt',
                      value: item.refund!.reviewedByName,
                    ),
                  if (item.operatingRequest != null && item.operatingRequest!.reviewedByName.isNotEmpty)
                    InfoRow(
                      icon: Icons.verified_user_outlined,
                      label: 'Người phê duyệt',
                      value: item.operatingRequest!.reviewedByName,
                    ),
                ],
              ),
            ),
            if (widget.onPrimaryAction != null && widget.primaryActionLabel != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: widget.isPeriodClosed && item.kind != AccountantTxKind.cashbookEntry
                    ? '${widget.primaryActionLabel!} (Kỳ đã khóa)'
                    : widget.primaryActionLabel!,
                icon: Icons.arrow_forward_rounded,
                onPressed: widget.isPeriodClosed && item.kind != AccountantTxKind.cashbookEntry
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        widget.onPrimaryAction!();
                      },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
