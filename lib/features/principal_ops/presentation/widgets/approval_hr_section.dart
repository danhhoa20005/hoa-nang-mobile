import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'principal_approval_card_wrapper.dart';
import 'principal_approval_detail_helpers.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Khối phê duyệt Nhân sự (Đơn nghỉ phép & Bổ sung chấm công) dùng **Lucian #455** kèm mở chi tiết (`PR03`).
class ApprovalHrSection extends StatelessWidget {
  const ApprovalHrSection({
    super.key,
    required this.currentUserId,
    required this.busy,
    required this.staffLeaves,
    required this.corrections,
    this.showCorrections = true,
    this.categoryFilter = 'all',
    required this.onReviewLeave,
    this.onReviewCorrection,
  });

  final String currentUserId;
  final bool busy;
  final List<StaffLeaveApprovalItem> staffLeaves;
  final List<TimekeepingCorrectionItem> corrections;
  final bool showCorrections;
  final String categoryFilter;
  final void Function(StaffLeaveApprovalItem item, bool approve) onReviewLeave;
  final void Function(TimekeepingCorrectionItem item, bool approve)? onReviewCorrection;

  @override
  Widget build(BuildContext context) {
    final showLeaves = categoryFilter == 'all' || categoryFilter == 'leave';
    final showCorr =
        showCorrections && onReviewCorrection != null && (categoryFilter == 'all' || categoryFilter == 'correction');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLeaves) ...[
          AppSectionHeader(title: 'Đơn nghỉ phép nhân sự (${staffLeaves.length})', topPadding: AppSpacing.xs),
          if (staffLeaves.isEmpty)
            const PrincipalEmptyQueueCard(message: 'Không có đơn nghỉ phép nhân sự chờ duyệt.')
          else
            for (final item in staffLeaves) ...[
              PrincipalApprovalCardWrapper(
                onTapDetail: () => PrincipalApprovalDetailSheets.staffLeave(
                  context,
                  item: item,
                  busy: busy,
                  onApprove: () => onReviewLeave(item, true),
                  onReject: () => onReviewLeave(item, false),
                ),
                child: LucianApprovalCard(
                  title: item.employeeName,
                  subtitle:
                      '${Formatters.date(item.startDate)} → ${Formatters.date(item.endDate)} · ${item.totalDays} ngày',
                  highlightText: item.reason,
                  icon: Icons.event_busy_rounded,
                  phase: LucianApprovalPhase.pending,
                  approveLabel: 'Duyệt nghỉ',
                  rejectLabel: 'Từ chối',
                  onApprove: busy ? null : () => onReviewLeave(item, true),
                  onReject: busy ? null : () => onReviewLeave(item, false),
                  metaChip: AppStatusChip(
                    label: PrincipalApprovalLabels.staffLeaveType(item.leaveType),
                    tone: StatusTone.info,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showCorr) ...[
          AppSectionHeader(title: 'Đơn bổ sung chấm công (${corrections.length})', topPadding: AppSpacing.md),
          if (corrections.isEmpty)
            const PrincipalEmptyQueueCard(message: 'Không có đơn bổ sung chấm công chờ duyệt.')
          else
            for (final item in corrections) ...[
              _CorrectionApprovalCard(
                item: item,
                isSelf: item.isSelfRequested(currentUserId),
                busy: busy,
                onApprove: () => onReviewCorrection!(item, true),
                onReject: () => onReviewCorrection!(item, false),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ],
    );
  }
}

class _CorrectionApprovalCard extends StatelessWidget {
  const _CorrectionApprovalCard({
    required this.item,
    required this.isSelf,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final TimekeepingCorrectionItem item;
  final bool isSelf;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final typeLabel = PrincipalApprovalLabels.adjustmentType(item.adjustmentType);
    return PrincipalApprovalCardWrapper(
      onTapDetail: () => PrincipalApprovalDetailSheets.correction(
        context,
        item: item,
        isSelf: isSelf,
        busy: busy,
        onApprove: onApprove,
        onReject: onReject,
      ),
      child: LucianApprovalCard(
        title: item.employeeName,
        subtitle: '$typeLabel · ${Formatters.date(item.workDate)} lúc ${item.requestedTime}',
        highlightText: item.reason,
        icon: Icons.access_time_filled_rounded,
        phase: LucianApprovalPhase.pending,
        approveLabel: 'Phê duyệt',
        rejectLabel: 'Từ chối',
        onApprove: (busy || isSelf) ? null : onApprove,
        onReject: (busy || isSelf) ? null : onReject,
        metaChip: AppStatusChip(
          label: isSelf ? 'Tự lập' : 'v${item.version}',
          tone: isSelf ? StatusTone.danger : StatusTone.neutral,
          dense: true,
        ),
        footerNote: isSelf ? 'Không thể tự duyệt phiếu của mình.' : null,
      ),
    );
  }
}
