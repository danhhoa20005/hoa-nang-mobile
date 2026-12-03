import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Phân mục 1 của Tab Học phí: Hóa đơn, bộ lọc lớp/trạng thái, tìm kiếm & lập hàng loạt.
class TuitionInvoicesTab extends StatelessWidget {
  const TuitionInvoicesTab({
    super.key,
    required this.state,
    required this.searchController,
    required this.onClassroomChanged,
    required this.onStatusChanged,
    required this.onSearchChanged,
    required this.onClearFilters,
    required this.onOpenBulkCreate,
    required this.onOpenInvoiceActions,
    this.onLoadMoreInvoices,
  });

  final AccountantTuitionState state;
  final TextEditingController searchController;
  final ValueChanged<String?> onClassroomChanged;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearFilters;
  final VoidCallback onOpenBulkCreate;
  final ValueChanged<AccountantInvoice> onOpenInvoiceActions;
  final VoidCallback? onLoadMoreInvoices;

  static const _statusChoices = <(String?, String)>[
    (null, 'Tất cả'),
    ('unpaid', 'Chưa thu'),
    ('partial', 'Thu 1 phần'),
    ('paid', 'Đã thu đủ'),
    ('overdue', 'Quá hạn'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isClosed = state.isPeriodClosed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Danh sách hóa đơn (${state.invoiceTotal > 0 ? state.invoiceTotal : state.invoices.length})',
                style: theme.textTheme.titleMedium,
              ),
            ),
            AppButton(
              label: 'Lập hàng loạt',
              icon: Icons.library_add_outlined,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: isClosed ? null : onOpenBulkCreate,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          controller: searchController,
          hint: 'Tìm theo tên học sinh hoặc lớp...',
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.classrooms.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppFilterChip(
                  label: 'Tất cả lớp',
                  selected: state.classroomFilter == null,
                  onSelected: (_) => onClassroomChanged(null),
                ),
                const SizedBox(width: AppSpacing.xs),
                for (final cls in state.classrooms) ...[
                  AppFilterChip(
                    label: cls.name,
                    selected: state.classroomFilter == cls.id,
                    onSelected: (_) => onClassroomChanged(cls.id),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (code, label) in _statusChoices) ...[
                AppFilterChip(
                  label: label,
                  selected: state.statusFilter == code,
                  onSelected: (_) => onStatusChanged(code),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.invoices.isEmpty && state.hasActiveFilters)
          AppFilterEmptyState(
            title: 'Không tìm thấy hóa đơn phù hợp',
            message: 'Thử điều chỉnh từ khóa, lớp hoặc trạng thái lọc hiện tại.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: onClearFilters,
          )
        else if (state.invoices.isEmpty)
          const AppEmptyState(
            title: 'Chưa có hóa đơn trong kỳ này',
            message: 'Bấm Lập hàng loạt để tạo hóa đơn học phí cho kỳ đang chọn.',
            icon: Icons.receipt_long_outlined,
          )
        else ...[
          for (final invoice in state.invoices) ...[
            _InvoiceCard(invoice: invoice, onTap: () => onOpenInvoiceActions(invoice)),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (state.hasMoreInvoices || state.loadingMoreInvoices)
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Đang hiển thị ${state.invoices.length}/${state.invoiceTotal} hóa đơn (Trang ${state.invoicePage}/${state.invoiceTotalPages})',
                      style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.muted),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppButton(
                    label: 'Tải thêm',
                    icon: Icons.expand_more_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: state.loadingMoreInvoices,
                    onPressed: state.loadingMoreInvoices ? null : onLoadMoreInvoices,
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final AccountantInvoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final statusPres = StatusPresentation.invoice(context, invoice.status);
    final overdue = invoice.isOverdue();

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(invoice.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${invoice.className} · Kỳ ${invoice.period}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: Wrap(
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              children: [
                statusPres.chip(dense: true),
                if (overdue)
                  const AppStatusChip(
                    dense: true,
                    label: 'Quá hạn',
                    tone: StatusTone.danger,
                    icon: Icons.warning_amber_rounded,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          MoneyRow(label: 'Tổng phải thu', value: Formatters.money(invoice.totalAmount)),
          MoneyRow(label: 'Đã thu', value: Formatters.money(invoice.paidAmount), valueColor: semantic.success),
          MoneyRow(
            label: 'Còn phải thu',
            value: Formatters.money(invoice.remainingAmount),
            emphasize: true,
            valueColor: invoice.remainingAmount > 0 ? semantic.danger : semantic.success,
          ),
          if (invoice.dueDate != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Hạn đóng: ${Formatters.date(invoice.dueDate)} · Chạm để thu tiền / biên lai',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ],
        ],
      ),
    );
  }
}
