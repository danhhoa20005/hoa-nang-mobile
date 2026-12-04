import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

export 'accountant_payroll_detail_sheet.dart';

/// Bottom sheet chi tiết khoản chi mua sắm đã ghi sổ (`AC08` — chỉ đọc).
Future<void> showAccountantPurchaseExpenseDetailSheet(BuildContext context, {required PurchaseExpenseRecord record}) {
  return showAppBottomSheet<void>(
    context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      final theme = Theme.of(ctx);
      final semantic = ctx.semantic;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCardHeader(
                title: Text(
                  l10n.acctPurchaseDetailTitle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${record.orderCode} · ${record.supplierName}',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                ),
                trailing: AppStatusChip(dense: true, label: l10n.acctRecordedBadge, tone: StatusTone.success),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoneyRow(
                      label: l10n.acctExpenseAmountLabel,
                      value: Formatters.money(record.amount),
                      emphasize: true,
                      valueColor: semantic.danger,
                    ),
                    const Divider(height: AppSpacing.md),
                    InfoRow(
                      icon: Icons.shopping_bag_outlined,
                      label: l10n.acctPurchaseOrderCodeLabel,
                      value: record.orderCode,
                    ),
                    InfoRow(icon: Icons.store_outlined, label: l10n.acctSupplierLabel, value: record.supplierName),
                    InfoRow(
                      icon: Icons.category_outlined,
                      label: l10n.acctCategoryTypeLabel,
                      value: l10n.acctPurchaseExpensesLabel,
                    ),
                    InfoRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: l10n.acctMethodLabel,
                      value: AccountingStatusHelpers.paymentMethodLabel(record.method),
                    ),
                    InfoRow(
                      icon: Icons.description_outlined,
                      label: l10n.acctDocumentNumberLabel,
                      value: record.documentNumber.isEmpty ? l10n.acctNotRecorded : record.documentNumber,
                    ),
                    InfoRow(
                      icon: Icons.tag_rounded,
                      label: l10n.acctTxnIdLabel,
                      value: record.transactionRef.isEmpty ? l10n.acctNoneLabel : record.transactionRef,
                    ),
                    if (record.recordedByName.isNotEmpty)
                      InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: l10n.acctRecordedByLabel,
                        value: record.recordedByName,
                      ),
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.acctPaidDateLabel,
                      value: Formatters.dateTime(record.paidAt),
                    ),
                    if (record.note.isNotEmpty)
                      InfoRow(icon: Icons.notes_rounded, label: l10n.acctNoteLabel, value: record.note),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Bottom sheet chi tiết khoản chi vận hành đã ghi sổ (`AC08` — chỉ đọc).
Future<void> showAccountantOperatingExpenseDetailSheet(BuildContext context, {required OperatingExpenseRecord record}) {
  return showAppBottomSheet<void>(
    context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      final theme = Theme.of(ctx);
      final semantic = ctx.semantic;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCardHeader(
                title: Text(
                  l10n.acctOperatingDetailTitle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${record.payee} · ${AccountingStatusHelpers.operatingCategoryLabel(record.category)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                ),
                trailing: AppStatusChip(dense: true, label: l10n.acctDisbursedBadge, tone: StatusTone.success),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoneyRow(
                      label: l10n.acctExpenseAmountLabel,
                      value: Formatters.money(record.amount),
                      emphasize: true,
                      valueColor: semantic.danger,
                    ),
                    const Divider(height: AppSpacing.md),
                    InfoRow(icon: Icons.business_outlined, label: l10n.acctPayeeLabel, value: record.payee),
                    InfoRow(
                      icon: Icons.category_outlined,
                      label: l10n.acctCategoryLabel,
                      value: AccountingStatusHelpers.operatingCategoryLabel(record.category),
                    ),
                    if (record.description.isNotEmpty)
                      InfoRow(
                        icon: Icons.subject_rounded,
                        label: l10n.acctExpenseContentLabel,
                        value: record.description,
                      ),
                    InfoRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: l10n.acctMethodLabel,
                      value: AccountingStatusHelpers.paymentMethodLabel(record.method),
                    ),
                    InfoRow(
                      icon: Icons.description_outlined,
                      label: l10n.acctDocumentNumberLabel,
                      value: record.documentNumber.isEmpty ? l10n.acctNotRecorded : record.documentNumber,
                    ),
                    InfoRow(
                      icon: Icons.tag_rounded,
                      label: l10n.acctTxnIdLabel,
                      value: record.transactionRef.isEmpty ? l10n.acctNoneLabel : record.transactionRef,
                    ),
                    InfoRow(
                      icon: Icons.verified_outlined,
                      label: l10n.acctApprovalBasisLabel,
                      value: record.approvalReference.isEmpty ? l10n.acctNotRecorded : record.approvalReference,
                    ),
                    if (record.recordedByName.isNotEmpty)
                      InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: l10n.acctRecordedByLabel,
                        value: record.recordedByName,
                      ),
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.acctPaidTimeLabel,
                      value: Formatters.dateTime(record.paidAt),
                    ),
                    if (record.note.isNotEmpty)
                      InfoRow(icon: Icons.notes_rounded, label: l10n.acctNoteLabel, value: record.note),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
