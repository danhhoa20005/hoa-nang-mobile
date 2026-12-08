import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';

/// Mở bottom sheet xem trước bản thông báo đầy đủ trước khi xác nhận gửi (T13).
///
/// Hiển thị lớp nhận, tiêu đề và toàn bộ nội dung thông báo như phụ huynh sẽ nhìn thấy.
Future<bool> showAnnouncementPreviewSheet(
  BuildContext context, {
  required String className,
  required String title,
  required String content,
}) async {
  final result = await showLucianBottomSheet<bool>(
    context,
    expandable: false,
    builder: (ctx) => _AnnouncementPreviewSheet(className: className, title: title.trim(), content: content.trim()),
  );
  return result ?? false;
}

class _AnnouncementPreviewSheet extends StatelessWidget {
  const _AnnouncementPreviewSheet({required this.className, required this.title, required this.content});

  final String className;
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.announcementsConfirmTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.announcementsConfirmMessage(className),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (className.isNotEmpty) ...[
                    AppStatusChip(label: className, tone: StatusTone.primary, icon: Icons.groups_outlined, dense: true),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(content, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax &&
                MediaQuery.textScalerOf(context).scale(1.0) >= 1.35) ...[
              AppButton(
                label: l10n.commonSend,
                icon: Icons.send_rounded,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n.commonEdit,
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.commonEdit,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: l10n.commonSend,
                      icon: Icons.send_rounded,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
