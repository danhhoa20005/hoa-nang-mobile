import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'principal_approval_card_wrapper.dart';
import 'principal_approval_detail_helpers.dart';
import 'principal_approval_labels.dart';

/// Thẻ duyệt Đề xuất chi vận hành chuẩn **Lucian #455** (kèm chặn tự duyệt và mở chi tiết `PR03`).
class ExpenseApprovalCard extends StatelessWidget {
  const ExpenseApprovalCard({
    super.key,
    required this.item,
    required this.isSelf,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final OperatingExpenseApprovalItem item;
  final bool isSelf;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phase = switch (item.status) {
      'approved' => LucianApprovalPhase.approved,
      'rejected' => LucianApprovalPhase.rejected,
      _ => LucianApprovalPhase.pending,
    };

    return PrincipalApprovalCardWrapper(
      onTapDetail: () => PrincipalApprovalDetailSheets.expense(
        context,
        item: item,
        isSelf: isSelf,
        busy: busy,
        onApprove: onApprove,
        onReject: onReject,
      ),
      child: LucianApprovalCard(
        title: item.payee,
        subtitle: l10n.prinExpenseCardSubtitle(
          item.requestedByName,
          PrincipalApprovalLabels.operatingExpenseCategory(item.category),
        ),
        highlightText: '${Formatters.money(item.amount)} — ${item.description}',
        icon: Icons.receipt_long_outlined,
        phase: phase,
        approveLabel: l10n.commonApprove,
        rejectLabel: l10n.commonReject,
        onApprove: (busy || isSelf) ? null : onApprove,
        onReject: (busy || isSelf) ? null : onReject,
        metaChip: AppStatusChip(
          label: isSelf ? l10n.prinSelfCreatedTag : Formatters.money(item.amount),
          tone: isSelf ? StatusTone.danger : StatusTone.warning,
          dense: true,
        ),
        footerNote: isSelf ? l10n.prinNoSelfApproveProposal : null,
      ),
    );
  }
}

/// Thẻ duyệt Yêu cầu hoàn học phí / tiền ăn chuẩn **Lucian #455** (kèm chặn tự duyệt và mở chi tiết `PR03`).
class RefundApprovalCard extends StatelessWidget {
  const RefundApprovalCard({
    super.key,
    required this.item,
    required this.isSelf,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final RefundApprovalItem item;
  final bool isSelf;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phase = switch (item.status) {
      'approved' => LucianApprovalPhase.approved,
      'rejected' => LucianApprovalPhase.rejected,
      _ => LucianApprovalPhase.pending,
    };

    return PrincipalApprovalCardWrapper(
      onTapDetail: () => PrincipalApprovalDetailSheets.refund(
        context,
        item: item,
        isSelf: isSelf,
        busy: busy,
        onApprove: onApprove,
        onReject: onReject,
      ),
      child: LucianApprovalCard(
        title: '${item.studentName} · ${item.className}',
        subtitle: l10n.prinRefundCardSubtitle(item.period, item.requestedByName),
        highlightText: l10n.prinRefundHighlight(Formatters.money(item.amount), item.reason),
        icon: Icons.currency_exchange_rounded,
        phase: phase,
        approveLabel: l10n.prinApproveRefundBtn,
        rejectLabel: l10n.commonReject,
        onApprove: (busy || isSelf) ? null : onApprove,
        onReject: (busy || isSelf) ? null : onReject,
        metaChip: AppStatusChip(
          label: isSelf ? l10n.prinSelfCreatedTag : Formatters.money(item.amount),
          tone: isSelf ? StatusTone.danger : StatusTone.info,
          dense: true,
        ),
        footerNote: isSelf ? l10n.prinNoSelfApproveRequest : null,
      ),
    );
  }
}
