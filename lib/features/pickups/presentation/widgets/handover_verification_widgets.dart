import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';

/// Thanh tiêu đề bottom sheet xác minh bàn giao trẻ.
class HandoverSheetHeader extends StatelessWidget {
  const HandoverSheetHeader({super.key, required this.item});

  final PickupRosterItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final attendance = StatusPresentation.attendance(context, item.attendanceStatus);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pickupsHandoverSheetTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(item.fullName, style: theme.textTheme.titleSmall),
                    attendance.chip(dense: true),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.commonClose,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

/// Cảnh báo nổi bật khi học sinh đang được điểm danh vắng hôm nay.
class HandoverAbsentBanner extends StatelessWidget {
  const HandoverAbsentBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.input),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: semantic.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              context.l10n.pickupsAbsentWarningBanner,
              style: theme.textTheme.bodyMedium?.copyWith(color: semantic.warning, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Khối hiển thị ảnh người đón đã đăng ký để giáo viên đối chiếu trực tiếp,
/// hoặc thông báo đối chiếu giấy tờ tùy thân khi hồ sơ chưa có ảnh hợp lệ.
class HandoverPickerPhotoCard extends StatelessWidget {
  const HandoverPickerPhotoCard({super.key, required this.photoUrl});

  final String? photoUrl;

  static bool _isValidHttpsPhotoUrl(String raw) {
    final uri = Uri.tryParse(raw);
    return uri != null && uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final url = photoUrl?.trim();

    if (url == null || url.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: AppRadius.input,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(Icons.badge_outlined, color: scheme.onSurfaceVariant, size: AppSizes.icon),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                l10n.pickupsPickerNoPhoto,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }

    final isSafeHttps = _isValidHttpsPhotoUrl(url);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.input,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.photo_camera_front_outlined, size: AppSizes.iconSm, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.pickupsPickerPhotoLabel, style: theme.textTheme.labelLarge)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.input,
            child: isSafeHttps
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    height: 140,
                    width: double.infinity,
                    cacheHeight: (140 * MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0)).round().clamp(160, 600),
                    semanticLabel: l10n.pickupsPickerPhotoLabel,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      final total = progress.expectedTotalBytes;
                      final value = total != null && total > 0 ? progress.cumulativeBytesLoaded / total : null;
                      return SizedBox(
                        height: 140,
                        child: Center(child: CircularProgressIndicator(value: value)),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        _PhotoErrorFallback(message: l10n.pickupsPickerPhotoFailed),
                  )
                : _PhotoErrorFallback(message: l10n.pickupsPickerPhotoFailed),
          ),
        ],
      ),
    );
  }
}

class _PhotoErrorFallback extends StatelessWidget {
  const _PhotoErrorFallback({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.input),
      child: Row(
        children: [
          Icon(Icons.broken_image_outlined, color: semantic.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning)),
          ),
        ],
      ),
    );
  }
}

/// Thẻ chọn một người đón (theo lịch đặt trước hoặc hồ sơ trẻ) trong bottom sheet.
class HandoverPickerOptionCard extends StatelessWidget {
  const HandoverPickerOptionCard({
    super.key,
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    this.extra,
  });

  final String value;
  final bool selected;
  final String title;
  final String subtitle;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.4) : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.input,
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: RadioListTile<String>(
        value: value,
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [if (subtitle.isNotEmpty) Text(subtitle), if (extra != null) Text(extra!)],
        ),
      ),
    );
  }
}
