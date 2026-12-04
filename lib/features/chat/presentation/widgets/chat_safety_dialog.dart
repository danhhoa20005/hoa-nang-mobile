import 'package:flutter/material.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/lucian_copy_button.dart';

/// Hộp thoại hướng dẫn an toàn & kênh phản ánh vi phạm chính thức tới nhà trường (HN-009).
///
/// HONESTY: Không tạo nút "Báo cáo/Chặn" giả khi backend chưa có endpoint moderation;
/// giải thích rõ kênh lưu trữ cuộc trò chuyện và phản ánh trực tiếp tới Ban Giám hiệu / văn phòng trường.
Future<void> showChatSafetyDialog(BuildContext context, {AppConfig? configOverride}) {
  final l10n = context.l10n;
  final config = configOverride ?? (sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null);
  final supportUrl = config?.supportUrl?.trim();

  if (supportUrl == null || supportUrl.isEmpty) {
    return showLucianDialog<void>(
      context: context,
      builder: (_) => LucianConfirmDialog(
        title: l10n.chatSafetyTitle,
        message: l10n.chatSafetyBody,
        confirmLabel: l10n.commonClose,
        showCancel: false,
        icon: Icons.shield_outlined,
      ),
    );
  }

  return showDialog<void>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      icon: Icon(Icons.shield_outlined, color: Theme.of(dialogCtx).colorScheme.primary),
      title: Text(l10n.chatSafetyTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.chatSafetyBody, style: Theme.of(dialogCtx).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    supportUrl,
                    style: Theme.of(dialogCtx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(dialogCtx).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                LucianCopyButton(text: supportUrl),
              ],
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(l10n.commonClose))],
    ),
  );
}
