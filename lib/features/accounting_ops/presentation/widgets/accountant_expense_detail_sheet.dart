import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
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
                  'Chi tiết chi mua sắm',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${record.orderCode} · ${record.supplierName}',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                ),
                trailing: const AppStatusChip(dense: true, label: 'Đã ghi sổ', tone: StatusTone.success),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoneyRow(
                      label: 'Số tiền chi',
                      value: Formatters.money(record.amount),
                      emphasize: true,
                      valueColor: semantic.danger,
                    ),
                    const Divider(height: AppSpacing.md),
                    InfoRow(icon: Icons.shopping_bag_outlined, label: 'Mã đơn mua', value: record.orderCode),
                    InfoRow(icon: Icons.store_outlined, label: 'Nhà cung cấp', value: record.supplierName),
                    const InfoRow(icon: Icons.category_outlined, label: 'Phân loại', value: 'Chi mua sắm'),
                    InfoRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Phương thức',
                      value: AccountingStatusHelpers.paymentMethodLabel(record.method),
                    ),
                    InfoRow(
                      icon: Icons.description_outlined,
                      label: 'Số chứng từ',
                      value: record.documentNumber.isEmpty ? 'Chưa ghi nhận' : record.documentNumber,
                    ),
                    InfoRow(
                      icon: Icons.tag_rounded,
                      label: 'Mã giao dịch',
                      value: record.transactionRef.isEmpty ? 'Không có' : record.transactionRef,
                    ),
                    if (record.recordedByName.isNotEmpty)
                      InfoRow(icon: Icons.person_outline_rounded, label: 'Người ghi sổ', value: record.recordedByName),
                    InfoRow(icon: Icons.schedule_rounded, label: 'Ngày chi', value: Formatters.dateTime(record.paidAt)),
                    if (record.note.isNotEmpty)
                      InfoRow(icon: Icons.notes_rounded, label: 'Ghi chú', value: record.note),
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
                  'Chi tiết chi vận hành',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${record.payee} · ${AccountingStatusHelpers.operatingCategoryLabel(record.category)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                ),
                trailing: const AppStatusChip(dense: true, label: 'Đã giải ngân', tone: StatusTone.success),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoneyRow(
                      label: 'Số tiền chi',
                      value: Formatters.money(record.amount),
                      emphasize: true,
                      valueColor: semantic.danger,
                    ),
                    const Divider(height: AppSpacing.md),
                    InfoRow(icon: Icons.business_outlined, label: 'Đơn vị thụ hưởng', value: record.payee),
                    InfoRow(
                      icon: Icons.category_outlined,
                      label: 'Danh mục',
                      value: AccountingStatusHelpers.operatingCategoryLabel(record.category),
                    ),
                    if (record.description.isNotEmpty)
                      InfoRow(icon: Icons.subject_rounded, label: 'Nội dung chi', value: record.description),
                    InfoRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Phương thức',
                      value: AccountingStatusHelpers.paymentMethodLabel(record.method),
                    ),
                    InfoRow(
                      icon: Icons.description_outlined,
                      label: 'Số chứng từ',
                      value: record.documentNumber.isEmpty ? 'Chưa ghi nhận' : record.documentNumber,
                    ),
                    InfoRow(
                      icon: Icons.tag_rounded,
                      label: 'Mã giao dịch',
                      value: record.transactionRef.isEmpty ? 'Không có' : record.transactionRef,
                    ),
                    InfoRow(
                      icon: Icons.verified_outlined,
                      label: 'Căn cứ phê duyệt',
                      value: record.approvalReference.isEmpty ? 'Chưa ghi nhận' : record.approvalReference,
                    ),
                    if (record.recordedByName.isNotEmpty)
                      InfoRow(icon: Icons.person_outline_rounded, label: 'Người ghi sổ', value: record.recordedByName),
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: 'Thời gian chi',
                      value: Formatters.dateTime(record.paidAt),
                    ),
                    if (record.note.isNotEmpty)
                      InfoRow(icon: Icons.notes_rounded, label: 'Ghi chú', value: record.note),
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
