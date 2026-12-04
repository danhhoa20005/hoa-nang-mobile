import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'principal_approval_card_wrapper.dart';
import 'principal_approval_detail_helpers.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Khối phê duyệt Bếp ăn (Thực đơn tuần, Đề xuất bếp) & Mua sắm dùng **Lucian #455** kèm mở chi tiết (`PR03`).
class ApprovalKitchenProcurementSection extends StatelessWidget {
  const ApprovalKitchenProcurementSection({
    super.key,
    required this.currentUserId,
    required this.busy,
    required this.menus,
    this.kitchenRequests = const [],
    this.procurementRequests = const [],
    this.showRequests = true,
    this.categoryFilter = 'all',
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
  final String categoryFilter;
  final void Function(WeeklyMenuApprovalItem item, bool approve) onReviewMenu;
  final void Function(KitchenRequestApprovalItem item, bool approve)? onReviewKitchenRequest;
  final void Function(ProcurementRequestApprovalItem item, bool approve)? onReviewProcurementRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final urgentOnly = categoryFilter == 'urgent';
    final filteredMenus = urgentOnly ? menus.where((m) => m.allergyWarningCount > 0).toList() : menus;
    final filteredKitchen = urgentOnly
        ? kitchenRequests.where((k) => k.priority == 'urgent' || k.priority == 'high').toList()
        : kitchenRequests;
    final filteredProc = urgentOnly
        ? procurementRequests.where((p) => p.urgency == 'urgent' || p.urgency == 'critical').toList()
        : procurementRequests;

    final showMenuBlock = categoryFilter == 'all' || categoryFilter == 'menu' || urgentOnly;
    final showKitchenBlock =
        showRequests &&
        onReviewKitchenRequest != null &&
        (categoryFilter == 'all' || categoryFilter == 'kitchen' || urgentOnly);
    final showProcBlock =
        showRequests &&
        onReviewProcurementRequest != null &&
        (categoryFilter == 'all' || categoryFilter == 'procurement' || urgentOnly);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showMenuBlock) ...[
          AppSectionHeader(title: l10n.prinPendingMenusHeader(filteredMenus.length), topPadding: AppSpacing.xs),
          if (filteredMenus.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyMenusQueue)
          else
            for (final item in filteredMenus) ...[
              _MenuApprovalCard(
                item: item,
                isSelf: item.isSelfCreated(currentUserId),
                busy: busy,
                onApprove: () => onReviewMenu(item, true),
                onReturn: () => onReviewMenu(item, false),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showKitchenBlock) ...[
          AppSectionHeader(title: l10n.prinKitchenRequestsHeader(filteredKitchen.length), topPadding: AppSpacing.md),
          if (filteredKitchen.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyKitchenRequestsQueue)
          else
            for (final item in filteredKitchen) ...[
              PrincipalApprovalCardWrapper(
                onTapDetail: () => PrincipalApprovalDetailSheets.kitchenRequest(
                  context,
                  item: item,
                  busy: busy,
                  onApprove: () => onReviewKitchenRequest!(item, true),
                  onReject: () => onReviewKitchenRequest!(item, false),
                ),
                child: LucianApprovalCard(
                  title: '${item.requestCode} · ${item.title}',
                  subtitle: l10n.prinKitchenReqSubtitle(item.requestedByName, item.itemCount),
                  highlightText: l10n.prinEstimatedCostHighlight(Formatters.money(item.totalEstimatedCost)),
                  icon: Icons.soup_kitchen_outlined,
                  phase: LucianApprovalPhase.pending,
                  approveLabel: l10n.prinApproveProposalBtn,
                  rejectLabel: l10n.commonReject,
                  onApprove: busy ? null : () => onReviewKitchenRequest!(item, true),
                  onReject: busy ? null : () => onReviewKitchenRequest!(item, false),
                  metaChip: AppStatusChip(
                    label: Formatters.money(item.totalEstimatedCost),
                    tone: StatusTone.warning,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showProcBlock) ...[
          AppSectionHeader(title: l10n.prinProcurementHeader(filteredProc.length), topPadding: AppSpacing.md),
          if (filteredProc.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyProcurementQueue)
          else
            for (final item in filteredProc) ...[
              PrincipalApprovalCardWrapper(
                onTapDetail: () => PrincipalApprovalDetailSheets.procurement(
                  context,
                  item: item,
                  busy: busy,
                  onApprove: () => onReviewProcurementRequest!(item, true),
                  onReject: () => onReviewProcurementRequest!(item, false),
                ),
                child: LucianApprovalCard(
                  title: '${PrincipalApprovalLabels.procurementCategory(item.category)} · ${item.requesterName}',
                  subtitle: l10n.prinDeptItemCountSubtitle(item.requesterDepartment, item.itemCount),
                  highlightText: '${Formatters.money(item.totalEstimatedCost)} — ${item.reason}',
                  icon: Icons.shopping_bag_outlined,
                  phase: LucianApprovalPhase.pending,
                  approveLabel: l10n.prinApproveProcurementBtn,
                  rejectLabel: l10n.commonReject,
                  onApprove: busy ? null : () => onReviewProcurementRequest!(item, true),
                  onReject: busy ? null : () => onReviewProcurementRequest!(item, false),
                  metaChip: AppStatusChip(
                    label: Formatters.money(item.totalEstimatedCost),
                    tone: StatusTone.info,
                    dense: true,
                  ),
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
    final l10n = context.l10n;
    final hasAllergy = item.allergyWarningCount > 0;
    return PrincipalApprovalCardWrapper(
      detailLabel: l10n.prinViewWeeklyMenu,
      onTapDetail: () => PrincipalApprovalDetailSheets.menu(
        context,
        item: item,
        isSelf: isSelf,
        busy: busy,
        onApprove: onApprove,
        onReturn: onReturn,
      ),
      child: LucianApprovalCard(
        title: l10n.prinWeekAndClass(item.weekNumber, item.className),
        subtitle: l10n.prinMenuDateCreatorSubtitle(
          Formatters.date(item.startDate),
          Formatters.date(item.endDate),
          item.createdByName,
        ),
        highlightText: hasAllergy
            ? l10n.prinMenuAllergyWarningText(item.allergyWarningCount)
            : l10n.prinMenuReadyPublishText(item.schoolYear),
        icon: Icons.restaurant_menu_rounded,
        phase: LucianApprovalPhase.pending,
        approveLabel: l10n.prinApproveAndPublish,
        rejectLabel: l10n.prinReturnForEdit,
        onApprove: (busy || isSelf) ? null : onApprove,
        onReject: busy ? null : onReturn,
        metaChip: AppStatusChip(
          label: hasAllergy ? l10n.prinAllergyCountChip(item.allergyWarningCount) : l10n.prinReadyChip,
          tone: hasAllergy ? StatusTone.danger : StatusTone.success,
          dense: true,
        ),
        footerNote: isSelf ? l10n.prinNoSelfApproveMenu : null,
      ),
    );
  }
}
