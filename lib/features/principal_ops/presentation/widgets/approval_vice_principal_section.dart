import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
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
    this.titlePrefix = 'Đơn xin nghỉ học sinh',
  });

  final List<StudentLeaveItem> items;
  final bool busy;
  final void Function(StudentLeaveItem item, bool approve) onReview;
  final String titlePrefix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: '$titlePrefix (${items.length})', topPadding: AppSpacing.sm),
        if (items.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Chưa có đơn xin nghỉ học sinh cần xử lý.')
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
                subtitle:
                    '${Formatters.dateKeyDisplay(item.startDate)} → ${Formatters.dateKeyDisplay(item.endDate)} · PH: ${item.requesterName}',
                highlightText: item.reason,
                icon: Icons.child_care_rounded,
                phase: _phaseOf(item.status),
                statusLabel: _statusText(item.status),
                approveLabel: 'Duyệt đơn',
                rejectLabel: 'Từ chối',
                onApprove: (busy || item.status != 'pending') ? null : () => onReview(item, true),
                onReject: (busy || item.status != 'pending') ? null : () => onReview(item, false),
                metaChip: _statusChip(item.status),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Góp ý phụ huynh (${items.length})', topPadding: AppSpacing.md),
        if (items.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Chưa có góp ý phụ huynh chờ phản hồi.')
        else
          for (final item in items) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text(item.subject, style: theme.textTheme.titleSmall),
                    subtitle: Text(
                      'Bé ${item.studentName} (${item.className}) · PH: ${item.parentName}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: _statusChip(item.status),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(item.message, style: theme.textTheme.bodyMedium),
                  if (item.response.isNotEmpty) ...[
                    const Divider(height: AppSpacing.md),
                    Text(
                      'Phản hồi nhà trường: ${item.response}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (item.status != 'closed') ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: item.response.isEmpty ? 'Phản hồi phụ huynh' : 'Cập nhật phản hồi',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Yêu cầu sửa hồ sơ học sinh (${items.length})', topPadding: AppSpacing.md),
        if (items.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Chưa có yêu cầu cập nhật hồ sơ học sinh.')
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
                subtitle: 'Phụ huynh: ${item.requesterName}',
                highlightText: _changesSummary(item),
                icon: Icons.manage_accounts_rounded,
                phase: _phaseOf(item.status),
                statusLabel: _statusText(item.status),
                approveLabel: 'Duyệt cập nhật',
                rejectLabel: 'Từ chối',
                onApprove: (busy || item.status != 'pending') ? null : () => onReview(item, true),
                onReject: (busy || item.status != 'pending') ? null : () => onReview(item, false),
                metaChip: _statusChip(item.status),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  static String _changesSummary(ProfileChangeRequestItem item) {
    if (item.changes.isNotEmpty) {
      return item.changes.entries
          .take(2)
          .map((e) => '${PrincipalApprovalLabels.profileField(e.key)}: ${e.value}')
          .join(' · ');
    }
    return 'Trường đề nghị sửa: ${item.changedFields.isEmpty ? 'Thông tin hồ sơ' : item.changedFields.map(PrincipalApprovalLabels.profileField).join(', ')}';
  }
}

LucianApprovalPhase _phaseOf(String status) => switch (status) {
  'approved' || 'responded' || 'closed' => LucianApprovalPhase.approved,
  'rejected' || 'cancelled' => LucianApprovalPhase.rejected,
  _ => LucianApprovalPhase.pending,
};

AppStatusChip _statusChip(String status) => switch (status) {
  'approved' ||
  'responded' ||
  'closed' => AppStatusChip(label: _statusText(status), tone: StatusTone.success, dense: true),
  'rejected' => AppStatusChip(label: _statusText(status), tone: StatusTone.danger, dense: true),
  'cancelled' => AppStatusChip(label: _statusText(status), tone: StatusTone.neutral, dense: true),
  'in_progress' => AppStatusChip(label: _statusText(status), tone: StatusTone.info, dense: true),
  'pending' => AppStatusChip(label: _statusText(status), tone: StatusTone.warning, dense: true),
  _ => AppStatusChip(label: _statusText(status), tone: StatusTone.neutral, dense: true),
};

String _statusText(String status) => switch (status) {
  'approved' => 'Đã duyệt',
  'responded' => 'Đã phản hồi',
  'closed' => 'Đã đóng',
  'rejected' => 'Từ chối',
  'cancelled' => 'Đã hủy',
  'in_progress' => 'Đang xử lý',
  'pending' => 'Chờ duyệt',
  _ => 'Không xác định',
};
