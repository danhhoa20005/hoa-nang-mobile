import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../../domain/entities/app_release_info.dart';

/// Hiển thị hộp thoại thông báo bản phát hành mới điềm tĩnh chuẩn Green & Sunshine (`FR-020`).
///
/// NOTE:
/// - Hiển thị rõ phiên bản hiện tại vs phiên bản mới, ghi chú phát hành cuộn đọc được,
///   liên kết HTTPS chính thức có thể chọn/sao chép qua [LucianCopyButton], nút "Để sau" và "Đóng".
/// - Không chặn cưỡng bức thao tác công việc hằng ngày, không tự tải hoặc cài đặt tệp APK.
Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppReleaseInfo release,
  required String currentVersion,
  VoidCallback? onRemindLater,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogCtx) => AppUpdateDialog(
      release: release,
      currentVersion: currentVersion,
      onRemindLater: onRemindLater == null
          ? null
          : () {
              onRemindLater();
              Navigator.of(dialogCtx).pop();
            },
      onClose: () => Navigator.of(dialogCtx).pop(),
    ),
  );
}

class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({
    super.key,
    required this.release,
    required this.currentVersion,
    required this.onClose,
    this.onRemindLater,
  });

  final AppReleaseInfo release;
  final String currentVersion;
  final VoidCallback? onRemindLater;
  final VoidCallback onClose;

  static String _formatDisplayVersion(String raw) {
    final clean = AppReleaseInfo.normalizeVersion(raw);
    return clean.isEmpty ? raw : 'v$clean';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final notesBg = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final notesText = release.releaseNotes.trim().isEmpty
        ? l10n.settingsUpdateNoReleaseNotes
        : release.releaseNotes.trim();

    return AlertDialog(
      icon: Icon(Icons.system_update_alt_rounded, color: scheme.primary, size: AppSizes.iconFeature),
      title: Text(l10n.settingsUpdateAvailableTitle),
      actionsOverflowButtonSpacing: AppSpacing.xs,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidthPhone),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.settingsUpdateAvailableMessage, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  AppStatusChip(
                    label: l10n.settingsUpdateCurrentBadge(_formatDisplayVersion(currentVersion)),
                    tone: StatusTone.neutral,
                    icon: Icons.smartphone_rounded,
                  ),
                  AppStatusChip(
                    label: l10n.settingsUpdateNewBadge(_formatDisplayVersion(release.version)),
                    tone: StatusTone.success,
                    icon: Icons.new_releases_outlined,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.settingsUpdateReleaseNotesLabel,
                style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: notesBg,
                  borderRadius: AppRadius.input,
                  border: Border.all(color: context.tactile.outlineSubtle, width: AppSizes.borderWidth),
                ),
                child: SelectableText(notesText, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface)),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.settingsUpdateReleaseUrlLabel,
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      release.htmlUrl,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  LucianCopyButton(text: release.htmlUrl),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (onRemindLater != null)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
            onPressed: onRemindLater,
            child: Text(l10n.settingsUpdateRemindLater),
          ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
          onPressed: onClose,
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
