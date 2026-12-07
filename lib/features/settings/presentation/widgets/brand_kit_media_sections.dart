import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../auth/presentation/widgets/brand_mark.dart';

/// Khối Pattern lặp liền mạch (3 PNG) & Ảnh nền ứng dụng (8 WebP).
class BrandKitPatternsAndBackgrounds extends StatelessWidget {
  const BrandKitPatternsAndBackgrounds({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final patterns = <(String, String)>[
      (l10n.brandKitPatternSprout, HoaNangKitAssets.patternSprout),
      (l10n.brandKitPatternFlower, HoaNangKitAssets.patternFlower),
      (l10n.brandKitPatternCloud, HoaNangKitAssets.patternCloud),
    ];
    final backgrounds = <(String, String, Color)>[
      (l10n.brandKitBgCartoonLight, HoaNangKitAssets.bgLightCartoon, const Color(0xFFE7F7FF)),
      (l10n.brandKitBgCartoonDark, HoaNangKitAssets.bgDarkCartoon, AppPalette.darkBackground),
      (l10n.brandKitBgMeadowLight, HoaNangKitAssets.bgLightSoft, const Color(0xFFF3FBE8)),
      (l10n.brandKitBgStarryDark, HoaNangKitAssets.bgDarkSoft, AppPalette.darkBackground),
      (l10n.brandKitBgSplashWelcome, HoaNangBrandAssets.splashWelcomeArt, const Color(0xFFF3FBE8)),
      ('Onboarding 1', HoaNangBrandAssets.onboardingArt1, const Color(0xFFE3F5FF)),
      ('Onboarding 2', HoaNangBrandAssets.onboardingArt2, const Color(0xFFE3F5FF)),
      ('Onboarding 3', HoaNangBrandAssets.onboardingArt3, const Color(0xFFE3F5FF)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.brandKitSectionPatterns, topPadding: AppSpacing.xs),
        Row(
          children: [
            for (var i = 0; i < patterns.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 72,
                          width: double.infinity,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: isDark ? AppPalette.darkSurfaceSubtle : AppPalette.background,
                              image: DecorationImage(
                                image: AssetImage(patterns[i].$2),
                                repeat: ImageRepeat.repeat,
                                scale: 3.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppReadableText(
                        patterns[i].$1,
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                        singleLineOnly: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        AppSectionHeader(title: l10n.brandKitSectionBackgrounds, topPadding: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
            final bgCols = constraints.maxWidth < 280 ? 1 : 2;
            final bgAspect = (0.50 / (1.0 + (textScale - 1.0) * 0.15)).clamp(0.40, 0.50);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: backgrounds.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: bgCols,
                crossAxisSpacing: AppSpacing.xs,
                mainAxisSpacing: AppSpacing.xs,
                childAspectRatio: bgAspect,
              ),
              itemBuilder: (context, index) {
                final item = backgrounds[index];
                return AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(color: item.$3, borderRadius: BorderRadius.circular(14)),
                          clipBehavior: Clip.antiAlias,
                          alignment: Alignment.center,
                          child: AppKitImage(asset: item.$2, fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppReadableText(
                        item.$1,
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                        preferSingleLine: true,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// Khối bảng màu thương hiệu & ngôn ngữ hình khối chuẩn Board `brand_system.png`.
class BrandKitColorAndShapes extends StatelessWidget {
  const BrandKitColorAndShapes({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final swatches = <(String, String, Color)>[
      (l10n.brandKitSwatchOwlGreen, '#357D00', AppPalette.brandGreen),
      ('Feather Green', '#58CC02', AppPalette.sproutGreen),
      ('Mask Green', '#89E219', AppPalette.sproutLime),
      ('Macaw Blue', '#1CB0F6', AppPalette.macawBlue),
      ('Bee Gold', '#FFC800', AppPalette.sun),
      (l10n.brandKitSwatchEelPrimary, '#3C3C3C', AppPalette.ink),
    ];
    final tags = <(String, String, ActivityTone)>[
      (l10n.brandKitTagLearning, HoaNangKitAssets.stickerLeafPair, act.care),
      (l10n.brandKitTagGrowth, HoaNangKitAssets.stickerHeart, act.emotion),
      (l10n.brandKitTagNurturing, HoaNangKitAssets.stickerStar, act.meal),
      (l10n.brandKitTagSafety, HoaNangKitAssets.moduleSchool, act.learning),
      (l10n.brandKitTagPlayful, HoaNangKitAssets.stickerSun, act.sleep),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.brandKitSectionPalette, topPadding: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
            final cols = (constraints.maxWidth < 360 || textScale >= 1.35) ? 2 : 3;
            final swatchAspect = (1.05 / (1.0 + (textScale - 1.0) * 0.35)).clamp(0.68, 1.05);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: swatches.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: AppSpacing.xs,
                mainAxisSpacing: AppSpacing.xs,
                childAspectRatio: swatchAspect,
              ),
              itemBuilder: (context, index) {
                final s = swatches[index];
                return AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: s.$3,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: context.tactile.outlineSubtle),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppReadableText(
                        s.$1,
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                        preferSingleLine: true,
                      ),
                      AppReadableText(
                        s.$2,
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                        preferSingleLine: true,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        AppSectionHeader(title: l10n.brandKitSectionPillLanguage, topPadding: AppSpacing.md),
        AppCard(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 7),
                  decoration: BoxDecoration(color: tag.$3.container, borderRadius: AppRadius.chip),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppKitImage(asset: tag.$2, size: 16),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        tag.$1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: tag.$3.foreground,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
