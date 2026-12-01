import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/parent_feedback.dart';

/// Nhãn hiển thị cho nhóm góp ý.
String feedbackCategoryLabel(BuildContext context, FeedbackCategory category) {
  final l10n = context.l10n;
  return switch (category) {
    FeedbackCategory.general => l10n.feedbackCategoryGeneral,
    FeedbackCategory.health => l10n.feedbackCategoryHealth,
    FeedbackCategory.tuition => l10n.feedbackCategoryTuition,
    FeedbackCategory.service => l10n.feedbackCategoryService,
    FeedbackCategory.complaint => l10n.feedbackCategoryComplaint,
  };
}

/// Trạng thái góp ý: bổ sung `in_progress`/`closed` mà [StatusPresentation.request] chưa có.
StatusPresentation feedbackStatus(BuildContext context, String status) => switch (status) {
  'in_progress' => StatusPresentation(context.l10n.feedbackStatusInProgress, StatusTone.info, Icons.autorenew_rounded),
  'closed' => StatusPresentation(context.l10n.feedbackStatusClosed, StatusTone.neutral, Icons.lock_outline_rounded),
  _ => StatusPresentation.request(context, status),
};

/// Thẻ một góp ý kèm phản hồi của nhà trường (nếu có).
class FeedbackCard extends StatelessWidget {
  const FeedbackCard({super.key, required this.item});

  final ParentFeedback item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              feedbackStatus(context, item.status).chip(dense: true),
              AppStatusChip(
                label: feedbackCategoryLabel(context, item.category),
                tone: StatusTone.neutral,
                icon: Icons.label_outline_rounded,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.subject, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(item.message, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.feedbackSentAt(Formatters.dateTime(item.createdAt)), style: muted),
          if (item.hasResponse) ...[
            const Divider(height: AppSpacing.lg),
            Text(l10n.feedbackSchoolResponse, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(item.response, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.feedbackResponder(
                item.responderName.isEmpty ? l10n.commonNotAvailable : item.responderName,
                Formatters.dateTime(item.respondedAt),
              ),
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}
