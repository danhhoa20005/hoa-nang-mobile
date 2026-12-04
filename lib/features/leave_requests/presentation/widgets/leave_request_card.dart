import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/leave_request.dart';

/// Thẻ hiển thị một đơn xin nghỉ (chỉ đọc; dùng chung cho phụ huynh và giáo viên).
///
/// SECURITY: Không có bất kỳ nút duyệt/từ chối nào vì quyền duyệt đơn chỉ thuộc
/// Ban giám hiệu/Admin theo hợp đồng backend.
class LeaveRequestCard extends StatelessWidget {
  const LeaveRequestCard({super.key, required this.item, this.showStudent = false, this.showRequester = false});

  final LeaveRequest item;
  final bool showStudent;
  final bool showRequester;

  String _dateLabel(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final start = SchoolTime.parseDateKey(item.startDate);
    final end = SchoolTime.parseDateKey(item.endDate);
    final startText = start != null ? Formatters.date(start, locale) : item.startDate;
    final endText = end != null ? Formatters.date(end, locale) : item.endDate;
    if (item.startDate == item.endDate || endText.isEmpty) return startText;
    return context.l10n.leaveRequestsDateRange(startText, endText);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showStudent && item.studentName.isNotEmpty) ...[
                      Text(item.studentName, style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xxs),
                    ],
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            _dateLabel(context),
                            style: showStudent ? theme.textTheme.bodyMedium : theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              StatusPresentation.request(context, item.status).chip(dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.reason, style: theme.textTheme.bodyMedium),
          if (showRequester && item.requesterName.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.leaveRequestsRequester(item.requesterName), style: muted),
          ],
          if (item.hasReview) ...[
            const Divider(height: AppSpacing.lg),
            Text(l10n.leaveRequestsReviewSection, style: theme.textTheme.labelLarge),
            if (item.reviewNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(item.reviewNote, style: theme.textTheme.bodyMedium),
            ],
            if (item.reviewerName.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(l10n.leaveRequestsReviewer(item.reviewerName), style: muted),
            ],
          ],
        ],
      ),
    );
  }
}
