import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Khối phê duyệt Bếp ăn (Thực đơn tuần, Đề xuất bếp) & Mua sắm dùng **Lucian #455**.
class ApprovalKitchenProcurementSection extends StatelessWidget {
  const ApprovalKitchenProcurementSection({
    super.key,
    required this.currentUserId,
    required this.busy,
    required this.menus,
    this.kitchenRequests = const [],
    this.procurementRequests = const [],
    this.showRequests = true,
    required this.onReviewMenu,
    this.onReviewKitchenRequest,
    this.onReviewProcurementRequest,
  });

  final String currentUserId;
  final bool busy;
  final List<WeeklyMenuApprovalItem> menus;
  final List<KitchenRequestApprovalItem> kitchenRequests;
  final List<ProcurementRequestApprovalItem> procurementRequests;
  final bool showRequests;
  final void Function(WeeklyMenuApprovalItem item, bool approve) onReviewMenu;
  final void Function(KitchenRequestApprovalItem item, bool approve)? onReviewKitchenRequest;
  final void Function(ProcurementRequestApprovalItem item, bool approve)? onReviewProcurementRequest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Thực đơn tuần chờ duyệt (${menus.length})', topPadding: AppSpacing.xs),
        if (menus.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Không có thực đơn tuần nào chờ phê duyệt.')
        else
          for (final item in menus) ...[
            _MenuApprovalCard(
              item: item,
              isSelf: item.isSelfCreated(currentUserId),
              busy: busy,
              onApprove: () => onReviewMenu(item, true),
              onReturn: () => onReviewMenu(item, false),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        if (showRequests && onReviewKitchenRequest != null) ...[
          AppSectionHeader(title: 'Đề xuất nhà bếp (${kitchenRequests.length})', topPadding: AppSpacing.md),
          if (kitchenRequests.isEmpty)
            const PrincipalEmptyQueueCard(message: 'Không có đề xuất bếp chờ xử lý.')
          else
            for (final item in kitchenRequests) ...[
              LucianApprovalCard(
                title: '${item.requestCode} · ${item.title}',
                subtitle: 'Bếp: ${item.requestedByName} · ${item.itemCount} hạng mục',
                highlightText: 'Dự toán: ${Formatters.money(item.totalEstimatedCost)}',
                icon: Icons.soup_kitchen_outlined,
                phase: LucianApprovalPhase.pending,
                approveLabel: 'Duyệt đề xuất',
                rejectLabel: 'Từ chối',
                onApprove: busy ? null : () => onReviewKitchenRequest!(item, true),
                onReject: busy ? null : () => onReviewKitchenRequest!(item, false),
                metaChip: AppStatusChip(
                  label: Formatters.money(item.totalEstimatedCost),
                  tone: StatusTone.warning,
                  dense: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showRequests && onReviewProcurementRequest != null) ...[
          AppSectionHeader(title: 'Đề xuất mua sắm (${procurementRequests.length})', topPadding: AppSpacing.md),
          if (procurementRequests.isEmpty)
            const PrincipalEmptyQueueCard(message: 'Không có đề xuất mua sắm chờ phê duyệt.')
          else
            for (final item in procurementRequests) ...[
              LucianApprovalCard(
                title: '${PrincipalApprovalLabels.procurementCategory(item.category)} · ${item.requesterName}',
                subtitle: '${item.requesterDepartment} · ${item.itemCount} hạng mục',
                highlightText: '${Formatters.money(item.totalEstimatedCost)} — ${item.reason}',
                icon: Icons.shopping_bag_outlined,
                phase: LucianApprovalPhase.pending,
                approveLabel: 'Duyệt mua sắm',
                rejectLabel: 'Từ chối',
                onApprove: busy ? null : () => onReviewProcurementRequest!(item, true),
                onReject: busy ? null : () => onReviewProcurementRequest!(item, false),
                metaChip: AppStatusChip(
                  label: Formatters.money(item.totalEstimatedCost),
                  tone: StatusTone.info,
                  dense: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ],
    );
  }
}

class _MenuApprovalCard extends StatelessWidget {
  const _MenuApprovalCard({
    required this.item,
    required this.isSelf,
    required this.busy,
    required this.onApprove,
    required this.onReturn,
  });

  final WeeklyMenuApprovalItem item;
  final bool isSelf;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final hasAllergy = item.allergyWarningCount > 0;
    return LucianApprovalCard(
      title: 'Tuần ${item.weekNumber} · ${item.className}',
      subtitle:
          '${Formatters.date(item.startDate)} → ${Formatters.date(item.endDate)} · Lập bởi: ${item.createdByName}',
      highlightText: hasAllergy
          ? 'Có ${item.allergyWarningCount} lưu ý dị ứng cần kiểm tra kỹ trước khi công bố.'
          : 'Thực đơn năm học ${item.schoolYear} sẵn sàng công bố cho phụ huynh.',
      icon: Icons.restaurant_menu_rounded,
      phase: LucianApprovalPhase.pending,
      approveLabel: 'Duyệt & Công bố',
      rejectLabel: 'Trả lại sửa',
      onApprove: (busy || isSelf) ? null : onApprove,
      onReject: busy ? null : onReturn,
      metaChip: AppStatusChip(
        label: hasAllergy ? '${item.allergyWarningCount} dị ứng' : 'Sẵn sàng',
        tone: hasAllergy ? StatusTone.danger : StatusTone.success,
        dense: true,
      ),
      footerNote: isSelf ? 'Người lập thực đơn không thể tự phê duyệt.' : null,
    );
  }
}
