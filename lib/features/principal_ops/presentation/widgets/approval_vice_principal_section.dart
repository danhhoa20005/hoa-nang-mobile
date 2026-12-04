import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_card_wrapper.dart';
import 'principal_approval_detail_helpers.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Các thẻ duyệt Đơn nghỉ học sinh, Góp ý Phụ huynh và Yêu cầu đổi hồ sơ HS
/// (dùng chung cho Phó Hiệu trưởng ở tab Phê duyệt và cho Ban Giám hiệu ở tab Điều hành).
class StudentLeaveListSection extends StatelessWidget {
  const StudentLeaveListSection({
    super.key,
    required this.items,
    required this.busy,
    required this.onReview,
    this.titlePrefix,
  });

  final List<StudentLeaveItem> items;
  final bool busy;
  final void Function(StudentLeaveItem item, bool approve) onReview;
  final String? titlePrefix;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefix = titlePrefix ?? l10n.prinStudentLeaveHeader;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: '$prefix (${items.length})', topPadding: AppSpacing.sm),
        if (items.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyStudentLeaveQueue)
        else
          for (final item in items) ...[
            PrincipalApprovalCardWrapper(
              onTapDetail: () => PrincipalApprovalDetailSheets.studentLeave(
                context,
                item: item,
                busy: busy,
                onApprove: () => onReview(item, true),
                onReject: () => onReview(item, false),
              ),
              child: LucianApprovalCard(
                title: '${item.studentName} · ${item.className}',
                subtitle: l10n.prinStudentLeaveSubtitle(
                  Formatters.dateKeyDisplay(item.startDate),
                  Formatters.dateKeyDisplay(item.endDate),
                  item.requesterName,
                ),
                highlightText: item.reason,
                icon: Icons.child_care_rounded,
                phase: _phaseOf(item.status),
                statusLabel: _statusText(l10n, item.status),
                approveLabel: l10n.prinApproveRequest,
                rejectLabel: l10n.commonReject,
                onApprove: (busy || item.status != 'pending') ? null : () => onReview(item, true),
                onReject: (busy || item.status != 'pending') ? null : () => onReview(item, false),
                metaChip: _statusChip(l10n, item.status),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class ParentFeedbackListSection extends StatelessWidget {
  const ParentFeedbackListSection({super.key, required this.items, required this.busy, required this.onRespond});

  final List<ParentFeedbackItem> items;
  final bool busy;
  final ValueChanged<ParentFeedbackItem> onRespond;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinParentFeedbackHeader(items.length), topPadding: AppSpacing.md),
        if (items.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyParentFeedbackQueue)
        else
          for (final item in items) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text(item.subject, style: theme.textTheme.titleSmall),
                    subtitle: Text(
                      l10n.prinFeedbackCardSubtitle(item.studentName, item.className, item.parentName),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: _statusChip(l10n, item.status),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(item.message, style: theme.textTheme.bodyMedium),
                  if (item.response.isNotEmpty) ...[
                    const Divider(height: AppSpacing.md),
                    Text(
                      l10n.prinSchoolResponsePrefix(item.response),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (item.status != 'closed') ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: item.response.isEmpty ? l10n.prinRespondParentTitle : l10n.prinUpdateResponseBtn,
                      icon: Icons.reply_rounded,
                      variant: AppButtonVariant.outlined,
                      expand: false,
                      onPressed: busy ? null : () => onRespond(item),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class ProfileChangeListSection extends StatelessWidget {
  const ProfileChangeListSection({super.key, required this.items, required this.busy, required this.onReview});

  final List<ProfileChangeRequestItem> items;
  final bool busy;
  final void Function(ProfileChangeRequestItem item, bool approve) onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinProfileChangeHeader(items.length), topPadding: AppSpacing.md),
        if (items.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyProfileChangeQueue)
        else
          for (final item in items) ...[
            PrincipalApprovalCardWrapper(
              onTapDetail: () => PrincipalApprovalDetailSheets.profileChange(
                context,
                item: item,
                busy: busy,
                onApprove: () => onReview(item, true),
                onReject: () => onReview(item, false),
              ),
              child: LucianApprovalCard(
                title: '${item.studentName} · ${item.className}',
                subtitle: l10n.prinParentLabel(item.requesterName),
                highlightText: _changesSummary(l10n, item),
                icon: Icons.manage_accounts_rounded,
                phase: _phaseOf(item.status),
                statusLabel: _statusText(l10n, item.status),
                approveLabel: l10n.prinApproveUpdateBtn,
                rejectLabel: l10n.commonReject,
                onApprove: (busy || item.status != 'pending') ? null : () => onReview(item, true),
                onReject: (busy || item.status != 'pending') ? null : () => onReview(item, false),
                metaChip: _statusChip(l10n, item.status),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  static String _changesSummary(AppLocalizations l10n, ProfileChangeRequestItem item) {
    if (item.changes.isNotEmpty) {
      return item.changes.entries
          .take(2)
          .map((e) => '${PrincipalApprovalLabels.profileField(e.key)}: ${e.value}')
          .join(' · ');
    }
    final fields = item.changedFields.isEmpty
        ? l10n.prinProfileInfoFallback
        : item.changedFields.map(PrincipalApprovalLabels.profileField).join(', ');
    return l10n.prinRequestedFieldsPrefix(fields);
  }
}

LucianApprovalPhase _phaseOf(String status) => switch (status) {
  'approved' || 'responded' || 'closed' => LucianApprovalPhase.approved,
  'rejected' || 'cancelled' => LucianApprovalPhase.rejected,
  _ => LucianApprovalPhase.pending,
};

AppStatusChip _statusChip(AppLocalizations l10n, String status) => switch (status) {
  'approved' ||
  'responded' ||
  'closed' => AppStatusChip(label: _statusText(l10n, status), tone: StatusTone.success, dense: true),
  'rejected' => AppStatusChip(label: _statusText(l10n, status), tone: StatusTone.danger, dense: true),
  'cancelled' => AppStatusChip(label: _statusText(l10n, status), tone: StatusTone.neutral, dense: true),
  'in_progress' => AppStatusChip(label: _statusText(l10n, status), tone: StatusTone.info, dense: true),
  'pending' => AppStatusChip(label: _statusText(l10n, status), tone: StatusTone.warning, dense: true),
  _ => AppStatusChip(label: _statusText(l10n, status), tone: StatusTone.neutral, dense: true),
};

String _statusText(AppLocalizations l10n, String status) => switch (status) {
  'approved' => l10n.statusApproved,
  'responded' => l10n.statusResponded,
  'closed' => l10n.prinStatusClosed,
  'rejected' => l10n.statusRejected,
  'cancelled' => l10n.statusCancelled,
  'in_progress' => l10n.prinStatusInProgress,
  'pending' => l10n.statusPending,
  _ => l10n.statusUnknown,
};
