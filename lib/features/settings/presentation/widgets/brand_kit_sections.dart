import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../auth/presentation/widgets/brand_mark.dart';

export 'brand_kit_media_sections.dart';

/// Mục tài nguyên PNG hiển thị trong thư viện nhận diện Hoa Nắng.
class BrandKitEntry {
  const BrandKitEntry(this.label, this.asset, {this.darkBackdrop = false});

  final String label;
  final String asset;
  final bool darkBackdrop;
}

/// Banner đầu trang Bộ nhận diện chuẩn Board `store_kit.png` với linh vật 3D Glass PNG & họa tiết lặp.
class BrandKitHeroBanner extends StatelessWidget {
  const BrandKitHeroBanner({super.key, required this.onReplayOnboarding});

  final VoidCallback onReplayOnboarding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;

    return AppCard(
      padding: EdgeInsets.zero,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [AppPalette.darkSurface, AppPalette.darkBrandContainer]
            : [AppPalette.brandContainer, AppPalette.sunGlow],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AppPatternOverlay(
              patternAsset: HoaNangKitAssets.patternFlower,
              opacity: isDark ? 0.08 : 0.25,
              scale: 3.2,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HoaNangLogoLockup(compact: true),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.brandKitHeroSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton.icon(
                        onPressed: onReplayOnboarding,
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark ? AppPalette.darkBrandGreen : AppPalette.brandGreen,
                          foregroundColor: isDark ? AppPalette.darkOnBrand : Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: Text(
                          l10n.brandKitHeroReplayOnboarding,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ExcludeSemantics(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppPalette.darkSurface.withValues(alpha: 0.7)
                          : Colors.white.withValues(alpha: 0.8),
                      borderRadius: AppRadius.card,
                      border: Border.all(color: tactile.outlineSubtle),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.xxs),
                    child: const AppKitImage(asset: HoaNangKitAssets.glassFullBody, size: 80),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lưới thẻ hiển thị bộ PNG với hộp thoại phóng to khi chạm.
class BrandKitAssetGrid extends StatelessWidget {
  const BrandKitAssetGrid({
    super.key,
    required this.entries,
    this.columns = 3,
    this.imageHeight = 64,
    this.aspectRatio = 0.92,
  });

  final List<BrandKitEntry> entries;
  final int columns;
  final double imageHeight;
  final double aspectRatio;

  void _openPreview(BuildContext context, BrandKitEntry entry) {
    AppHaptics.selection();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(entry.label, textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240, maxHeight: 220),
            child: AspectRatio(
              aspectRatio: 240 / 220,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: entry.darkBackdrop ? AppPalette.darkBackground : Theme.of(ctx).colorScheme.surfaceContainerLow,
                  borderRadius: AppRadius.card,
                ),
                child: AppKitImage(asset: entry.asset, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.l10n.commonClose))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
        final effectiveCols = (constraints.maxWidth < 340 || textScale >= 1.5) ? (columns > 2 ? 2 : columns) : columns;
        final scaledAspect = (aspectRatio / (1.0 + (textScale - 1.0) * 0.25)).clamp(0.55, aspectRatio);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: effectiveCols,
            crossAxisSpacing: AppSpacing.xs,
            mainAxisSpacing: AppSpacing.xs,
            childAspectRatio: scaledAspect,
          ),
          itemBuilder: (context, index) {
            final entry = entries[index];
            final previewBg = entry.darkBackdrop
                ? AppPalette.darkBackground
                : (isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle);
            return AppCard(
              onTap: () => _openPreview(context, entry),
              padding: const EdgeInsets.all(AppSpacing.xs + 2),
              semanticLabel: entry.label,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(color: previewBg, borderRadius: BorderRadius.circular(12)),
                      child: AppKitImage(asset: entry.asset, height: imageHeight, fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 32),
                    child: AppReadableText(
                      entry.label,
                      style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center,
                      minSingleLineScale: 0.74,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
