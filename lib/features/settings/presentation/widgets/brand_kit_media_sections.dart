import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/widgets/brand_mark.dart';

/// Khối Pattern lặp liền mạch (3 PNG) & Ảnh nền ứng dụng (8 WebP).
class BrandKitPatternsAndBackgrounds extends StatelessWidget {
  const BrandKitPatternsAndBackgrounds({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const patterns = <(String, String)>[
      ('Mầm lá', HoaNangKitAssets.patternSprout),
      ('Hoa nắng', HoaNangKitAssets.patternFlower),
      ('Mây trời', HoaNangKitAssets.patternCloud),
    ];
    const backgrounds = <(String, String, Color)>[
      ('Cartoon Sáng', HoaNangKitAssets.bgLightCartoon, Color(0xFFE7F7FF)),
      ('Cartoon Tối', HoaNangKitAssets.bgDarkCartoon, AppPalette.darkBackground),
      ('Đồng cỏ Sáng', HoaNangKitAssets.bgLightSoft, Color(0xFFF3FBE8)),
      ('Đêm sao Tối', HoaNangKitAssets.bgDarkSoft, AppPalette.darkBackground),
      ('Splash Chào mừng', HoaNangBrandAssets.splashWelcomeArt, Color(0xFFF3FBE8)),
      ('Onboarding 1', HoaNangBrandAssets.onboardingArt1, Color(0xFFE3F5FF)),
      ('Onboarding 2', HoaNangBrandAssets.onboardingArt2, Color(0xFFE3F5FF)),
      ('Onboarding 3', HoaNangBrandAssets.onboardingArt3, Color(0xFFE3F5FF)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(title: 'Họa tiết lặp liền mạch (3 PNG)', topPadding: AppSpacing.xs),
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
                      const SizedBox(height: 6),
                      Text(
                        patterns[i].$1,
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const AppSectionHeader(title: 'Ảnh nền & Màn chào (8 ảnh)', topPadding: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: backgrounds.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.xs,
            mainAxisSpacing: AppSpacing.xs,
            childAspectRatio: 0.50,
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
                  const SizedBox(height: 6),
                  Text(
                    item.$1,
                    style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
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
    final theme = Theme.of(context);
    final act = context.activityColors;
    const swatches = <(String, String, Color)>[
      ('Xanh Owl (CTA)', '#357D00', AppPalette.brandGreen),
      ('Feather Green', '#58CC02', AppPalette.sproutGreen),
      ('Mask Green', '#89E219', AppPalette.sproutLime),
      ('Macaw Blue', '#1CB0F6', AppPalette.macawBlue),
      ('Bee Gold', '#FFC800', AppPalette.sun),
      ('Eel (Chữ chính)', '#3C3C3C', AppPalette.ink),
    ];
    final tags = <(String, String, ActivityTone)>[
      ('Học tập', HoaNangKitAssets.stickerLeafPair, act.care),
      ('Phát triển', HoaNangKitAssets.stickerHeart, act.emotion),
      ('Nuôi dưỡng', HoaNangKitAssets.stickerStar, act.meal),
      ('An toàn', HoaNangKitAssets.moduleSchool, act.learning),
      ('Vui nhộn', HoaNangKitAssets.stickerSun, act.sleep),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(title: 'Bảng màu thương hiệu', topPadding: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: swatches.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: AppSpacing.xs,
            mainAxisSpacing: AppSpacing.xs,
            childAspectRatio: 1.05,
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
                  const SizedBox(height: 5),
                  Text(s.$1, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800), maxLines: 1),
                  Text(s.$2, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            );
          },
        ),
        const AppSectionHeader(title: 'Ngôn ngữ nhãn & thẻ pill', topPadding: AppSpacing.md),
        AppCard(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: tag.$3.container, borderRadius: AppRadius.chip),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppKitImage(asset: tag.$2, size: 16),
                      const SizedBox(width: 6),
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
