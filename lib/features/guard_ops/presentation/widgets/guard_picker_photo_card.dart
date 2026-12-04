import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_readable_text.dart';

/// Khối hiển thị ảnh chân dung người đón đã đăng ký để bảo vệ đối chiếu trực tiếp
/// trước khi tích xác nhận bàn giao trẻ (đồng bộ với `HandoverPickerPhotoCard` của giáo viên).
class GuardPickerPhotoCard extends StatelessWidget {
  const GuardPickerPhotoCard({super.key, required this.photoUrl, this.pickerName = ''});

  final String? photoUrl;
  final String pickerName;

  static bool _isValidHttpsPhotoUrl(String raw) {
    final uri = Uri.tryParse(raw);
    return uri != null && uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim() ?? '';
    if (url.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isSafeHttps = _isValidHttpsPhotoUrl(url);
    final label = pickerName.trim().isEmpty
        ? l10n.guardPickerPhotoDefaultLabel
        : l10n.guardPickerPhotoNamedLabel(pickerName.trim());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: tactile.outlineInteractive, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: tactile.outlineSubtle, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.photo_camera_front_outlined, size: AppSizes.iconSm, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppReadableText(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  preferSingleLine: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.input,
            child: isSafeHttps
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    height: 156,
                    width: double.infinity,
                    cacheHeight: (156 * MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0)).round().clamp(180, 640),
                    semanticLabel: label,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      final total = progress.expectedTotalBytes;
                      final value = total != null && total > 0 ? progress.cumulativeBytesLoaded / total : null;
                      return SizedBox(
                        height: 156,
                        child: Center(child: CircularProgressIndicator(value: value)),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => const _GuardPhotoErrorFallback(),
                  )
                : const _GuardPhotoErrorFallback(),
          ),
        ],
      ),
    );
  }
}

class _GuardPhotoErrorFallback extends StatelessWidget {
  const _GuardPhotoErrorFallback();

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: semantic.warningContainer,
        borderRadius: AppRadius.input,
        border: Border.all(color: AppPalette.beeGold),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.broken_image_outlined, color: semantic.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              context.l10n.guardPickerPhotoErrorMsg,
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
