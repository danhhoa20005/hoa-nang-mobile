import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_invoice_detail_bloc.dart';
import 'accountant_invoice_detail_sections.dart';
import 'accountant_student_tuition_sheet.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet Chi tiết hóa đơn hợp nhất (`AC04`):
/// - Định danh bé/lớp kèm lối mở `AC03` ("Hồ sơ học phí bé")
/// - Chi tiết khoản thu, nhật ký điều chỉnh từ máy chủ, lịch sử thanh toán chạm mở biên lai
/// - Chỉ hiển thị thao tác hợp quyền (`Thu học phí`, `Điều chỉnh khoản phí`) — KHÔNG có nút hủy hóa đơn.
Future<void> showAccountantInvoiceDetailSheet(
  BuildContext context, {
  required AccountantInvoice invoice,
  required bool isPeriodClosed,
  VoidCallback? onCollect,
  VoidCallback? onAdjust,
  ValueChanged<InvoicePaymentRecord>? onOpenReceipt,
  AccountantInvoiceDetailBloc? detailBloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => detailBloc != null
        ? BlocProvider.value(
            value: detailBloc..add(AccountantInvoiceDetailLoaded(invoice.id)),
            child: _InvoiceDetailBody(
              invoice: invoice,
              isPeriodClosed: isPeriodClosed,
              onCollect: onCollect,
              onAdjust: onAdjust,
              onOpenReceipt: onOpenReceipt,
              detailBloc: detailBloc,
            ),
          )
        : BlocProvider(
            create: (_) => sl<AccountantInvoiceDetailBloc>()..add(AccountantInvoiceDetailLoaded(invoice.id)),
            child: _InvoiceDetailBody(
              invoice: invoice,
              isPeriodClosed: isPeriodClosed,
              onCollect: onCollect,
              onAdjust: onAdjust,
              onOpenReceipt: onOpenReceipt,
            ),
          ),
  );
}

class _InvoiceDetailBody extends StatelessWidget {
  const _InvoiceDetailBody({
    required this.invoice,
    required this.isPeriodClosed,
    this.onCollect,
    this.onAdjust,
    this.onOpenReceipt,
    this.detailBloc,
  });

  final AccountantInvoice invoice;
  final bool isPeriodClosed;
  final VoidCallback? onCollect;
  final VoidCallback? onAdjust;
  final ValueChanged<InvoicePaymentRecord>? onOpenReceipt;
  final AccountantInvoiceDetailBloc? detailBloc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final statusPres = StatusPresentation.invoice(context, invoice.status);
    final overdue = invoice.isOverdue();

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCardHeader(
              title: Text(
                invoice.studentName,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${invoice.className} · Kỳ ${invoice.period}',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              ),
              trailing: Wrap(
                spacing: AppSpacing.xxs,
                children: [
                  statusPres.chip(dense: true),
                  if (overdue) const AppStatusChip(dense: true, label: 'Quá hạn', tone: StatusTone.danger),
                ],
              ),
            ),
            if (invoice.studentId.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: 'Hồ sơ học phí bé',
                  icon: Icons.person_search_outlined,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () {
                    final nav = Navigator.of(context);
                    final parentCtx = nav.context;
                    nav.pop();
                    showAccountantStudentTuitionSheet(
                      parentCtx,
                      studentId: invoice.studentId,
                      studentName: invoice.studentName,
                      className: invoice.className,
                      bloc: detailBloc,
                      onSelectInvoice: (selected) => showAccountantInvoiceDetailSheet(
                        parentCtx,
                        invoice: selected,
                        isPeriodClosed: isPeriodClosed,
                        onCollect: onCollect,
                        onAdjust: onAdjust,
                        onOpenReceipt: onOpenReceipt,
                        detailBloc: detailBloc,
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            AccountantInvoiceBreakdownCard(invoice: invoice),
            const SizedBox(height: AppSpacing.sm),
            _InvoiceServerHistorySection(invoiceId: invoice.id, onOpenReceipt: onOpenReceipt),
            if (invoice.canCollect || invoice.canAdjust) ...[
              const SizedBox(height: AppSpacing.md),
              if (invoice.canCollect && onCollect != null)
                AppButton(
                  label: isPeriodClosed ? 'Thu học phí (Kỳ đã khóa)' : 'Thu học phí',
                  icon: Icons.payments_outlined,
                  onPressed: isPeriodClosed
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onCollect!();
                        },
                ),
              if (invoice.canCollect && onCollect != null && invoice.canAdjust && onAdjust != null)
                const SizedBox(height: AppSpacing.xs),
              if (invoice.canAdjust && onAdjust != null)
                AppButton(
                  label: isPeriodClosed ? 'Điều chỉnh khoản phí (Kỳ đã khóa)' : 'Điều chỉnh khoản phí',
                  icon: Icons.tune_rounded,
                  variant: AppButtonVariant.outlined,
                  onPressed: isPeriodClosed
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onAdjust!();
                        },
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InvoiceServerHistorySection extends StatelessWidget {
  const _InvoiceServerHistorySection({required this.invoiceId, this.onOpenReceipt});

  final String invoiceId;
  final ValueChanged<InvoicePaymentRecord>? onOpenReceipt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantInvoiceDetailBloc, AccountantInvoiceDetailState>(
      builder: (context, state) {
        if (state.detailStatus == LoadStatus.loading || state.detailStatus == LoadStatus.initial) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Nhật ký điều chỉnh (${state.adjustments.length})', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            if (state.adjustmentsFailure != null)
              AppNoticeBanner(
                tone: StatusTone.warning,
                message: 'Chưa tải được lịch sử điều chỉnh: ${state.adjustmentsFailure!.message}',
                actionLabel: 'Thử lại',
                onAction: () =>
                    context.read<AccountantInvoiceDetailBloc>().add(AccountantInvoiceDetailLoaded(invoiceId)),
              )
            else if (state.adjustments.isEmpty)
              Text(
                'Chưa phát sinh điều chỉnh miễn giảm, phụ thu hay hoàn phí.',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              )
            else
              for (final adj in state.adjustments) ...[
                AccountantInvoiceAdjustmentRow(record: adj),
                const SizedBox(height: AppSpacing.xs),
              ],
            const SizedBox(height: AppSpacing.sm),
            Text('Lịch sử thanh toán & Biên lai (${state.payments.length})', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            if (state.paymentsFailure != null)
              AppNoticeBanner(
                tone: StatusTone.warning,
                message: 'Chưa tải được lịch sử thanh toán: ${state.paymentsFailure!.message}',
                actionLabel: 'Thử lại',
                onAction: () =>
                    context.read<AccountantInvoiceDetailBloc>().add(AccountantInvoiceDetailLoaded(invoiceId)),
              )
            else if (state.payments.isEmpty)
              Text(
                'Chưa có lần thu tiền nào cho hóa đơn này.',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              )
            else
              for (final pay in state.payments) ...[
                AppCard(
                  onTap: onOpenReceipt == null
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onOpenReceipt!(pay);
                        },
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: AppCardHeader(
                    title: Text(
                      pay.receiptNumber.isEmpty ? 'Phiếu thu' : pay.receiptNumber,
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '${Formatters.dateTime(pay.paidAt)} · ${AccountingStatusHelpers.paymentMethodLabel(pay.method)}'
                      '${pay.txnRef.isNotEmpty ? ' · GD ${pay.txnRef}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                    ),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.money(pay.amount),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: semantic.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (onOpenReceipt != null)
                          Text(
                            'Xem biên lai',
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        );
      },
    );
  }
}
