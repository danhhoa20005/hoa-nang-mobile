import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../../l10n/gen/pure_l10n.dart';

/// Các biến thể nhận diện chính thức từ bộ **Hoa Nắng App Asset Kit (Mầm Non — PNG)**.
enum BrandMarkVariant {
  /// Biểu tượng mầm cây 2 lá hiệu ứng thủy tinh mềm (PNG 512px).
  glass,

  /// Biểu tượng phẳng 2D sắc nét cho kích thước nhỏ (PNG 512px).
  flat,

  /// Biểu tượng ứng dụng vuông bo góc (PNG 512px dùng cho Splash, Header, Giới thiệu).
  appIcon,

  /// Biến thể đơn sắc xanh lá cho nền sáng (PNG 512px).
  monoGreen,

  /// Biến thể đơn sắc trắng cho nền đậm (PNG 512px).
  monoWhite,
}

/// Đường dẫn tập trung của bộ nhận diện & đồ họa `Hoa_Nang_App_Asset_Kit` (100% PNG/WebP sắc nét).
abstract final class HoaNangBrandAssets {
  static const String mascotGlass = HoaNangKitAssets.mascotGlass;
  static const String mascotFlat = HoaNangKitAssets.mascotFlat;
  static const String appIconRounded = HoaNangKitAssets.appIconRounded;
  static const String mascotMonoGreen = HoaNangKitAssets.mascotMonoGreen;
  static const String mascotMonoWhite = HoaNangKitAssets.mascotMonoWhite;
  static const String logoHorizontalLight = HoaNangKitAssets.logoHorizontalLight;
  static const String logoHorizontalDark = HoaNangKitAssets.logoHorizontalDark;
  static const String logoVerticalLight = HoaNangKitAssets.logoVerticalLight;
  static const String logoVerticalDark = HoaNangKitAssets.logoVerticalDark;

  // Minh họa 3D Glass độc lập từ 02_Standalone_Illustrations/png/
  static const String glassAppIconTransparent = HoaNangKitAssets.glassAppIconTransparent;
  static const String glassFullBody = HoaNangKitAssets.glassFullBody;
  static const String glassBadge = HoaNangKitAssets.glassBadge;
  static const String glassHorizontal = HoaNangKitAssets.glassHorizontal;
  static const String glassVertical = HoaNangKitAssets.glassVertical;

  // Linh vật 2D biểu cảm & hành động từ 03_Editable_2D/png/256/
  static const String mascotWave2d = HoaNangKitAssets.mascotWave;
  static const String mascotReading2d = HoaNangKitAssets.mascotReading;
  static const String mascotCelebrate2d = HoaNangKitAssets.mascotCelebrate;
  static const String mascotHoldingHeart2d = HoaNangKitAssets.mascotHoldingHeart;
  static const String mascotSearching2d = HoaNangKitAssets.mascotSearching;
  static const String mascotFullBody2d = HoaNangKitAssets.mascotFullBody;
  static const String mascotHalfBody2d = HoaNangKitAssets.mascotHalfBody;
  static const String mascotStateEmpty2d = HoaNangKitAssets.stateEmpty;
  static const String mascotStateSuccess2d = HoaNangKitAssets.stateSuccess;
  static const String mascotStateNoResults2d = HoaNangKitAssets.stateNoResults;
  static const String mascotStateLoading2d = HoaNangKitAssets.stateLoading;

  // Họa tiết lặp seamless PNG từ 06_Patterns/
  static const String patternSprout = HoaNangKitAssets.patternSprout;
  static const String patternFlower = HoaNangKitAssets.patternFlower;
  static const String patternCloud = HoaNangKitAssets.patternCloud;

  // Đồ họa & module icon PNG từ 04_Graphic_Elements/png/192/
  static const String graphicLeafPair = HoaNangKitAssets.stickerLeafPair;
  static const String graphicStar = HoaNangKitAssets.stickerStar;
  static const String graphicHeart = HoaNangKitAssets.stickerHeart;
  static const String graphicBook = HoaNangKitAssets.stickerBook;
  static const String graphicSun = HoaNangKitAssets.stickerSun;
  static const String graphicFlower = HoaNangKitAssets.stickerFlower;
  static const String moduleCalendar = HoaNangKitAssets.moduleCalendar;
  static const String moduleGallery = HoaNangKitAssets.moduleGallery;
  static const String moduleGrowth = HoaNangKitAssets.moduleGrowth;
  static const String moduleLearning = HoaNangKitAssets.moduleLearning;
  static const String moduleMessages = HoaNangKitAssets.moduleMessages;
  static const String moduleSchool = HoaNangKitAssets.moduleSchool;

  // Bộ 4 ảnh chính thức từ thư mục mamnon: 1 Splash + 3 Onboarding
  static const String splashWelcomeArt = 'assets/backgrounds/splash_welcome.webp';
  static const String onboardingArt1 = 'assets/backgrounds/onboarding_school.webp';
  static const String onboardingArt2 = 'assets/backgrounds/onboarding_play.webp';
  static const String onboardingArt3 = 'assets/backgrounds/onboarding_love.webp';

  // Ảnh nền minh họa chuẩn từ 05_Backgrounds/webp/
  static const String bgLightCartoon = HoaNangKitAssets.bgLightCartoon;
  static const String bgDarkCartoon = HoaNangKitAssets.bgDarkCartoon;
  static const String bgLightSoft = HoaNangKitAssets.bgLightSoft;
  static const String bgDarkSoft = HoaNangKitAssets.bgDarkSoft;
}

/// Biểu tượng thương hiệu chính thức Hoa Nắng School (Mầm Non hai lá xanh lá).
///
/// Hỗ trợ tùy chọn chạm nhún vui nhộn ([interactive]) và luôn tôn trọng Reduced Motion.
class BrandMark extends StatefulWidget {
  const BrandMark({
    super.key,
    this.size = 48,
    this.variant = BrandMarkVariant.glass,
    this.interactive = false,
    this.semanticLabel,
  });

  final double size;
  final BrandMarkVariant variant;
  final bool interactive;
  final String? semanticLabel;

  static String assetFor(BrandMarkVariant variant) => switch (variant) {
    BrandMarkVariant.glass => HoaNangKitAssets.glassAppIconTransparent,
    BrandMarkVariant.flat => HoaNangBrandAssets.mascotFlat,
    BrandMarkVariant.appIcon => HoaNangKitAssets.glassAppIconTransparent,
    BrandMarkVariant.monoGreen => HoaNangBrandAssets.mascotMonoGreen,
    BrandMarkVariant.monoWhite => HoaNangBrandAssets.mascotMonoWhite,
  };

  /// Trả về `true` cho các biến thể dùng logo 3D hoàn chỉnh cắt khung tròn đầy (`vòng tròn đủ`).
  static bool isFullCircleVariant(BrandMarkVariant variant) =>
      variant == BrandMarkVariant.glass || variant == BrandMarkVariant.appIcon;

  @override
  State<BrandMark> createState() => _BrandMarkState();
}

class _BrandMarkState extends State<BrandMark> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _hop;
  late final Animation<double> _scale;
  late final Animation<double> _tilt;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.wave);
    _hop = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: -7.0).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -7.0, end: 1.5).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.5, end: 0.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
    ]).animate(_controller);
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.94, end: 1.07).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.07, end: 0.98).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.98, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
    ]).animate(_controller);
    _tilt = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 0.07).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.07, end: -0.05).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.05, end: 0.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 32,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerBounce() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    AppHaptics.selection();
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final asset = BrandMark.assetFor(widget.variant);
    Widget mark;
    if (BrandMark.isFullCircleVariant(widget.variant)) {
      // Phóng 1.38x (căn tâm thực tế của asset 512px) trong ClipOval để lấp kín vòng tròn 360° không hở viền.
      mark = SizedBox.square(
        dimension: widget.size,
        child: ClipOval(
          child: Transform.scale(
            scale: 1.38,
            alignment: const Alignment(-0.014, 0.0),
            child: AppKitImage(
              asset: asset,
              size: widget.size,
              fit: BoxFit.cover,
              fallbackIcon: Icons.eco_rounded,
              label: widget.semanticLabel,
            ),
          ),
        ),
      );
    } else {
      mark = AppKitImage(asset: asset, size: widget.size, fallbackIcon: Icons.eco_rounded, label: widget.semanticLabel);
    }

    if (!widget.interactive) {
      return widget.semanticLabel == null ? ExcludeSemantics(child: mark) : mark;
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _triggerBounce,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          if (!_controller.isAnimating) return child!;
          return Transform.translate(
            offset: Offset(0, _hop.value),
            child: Transform.rotate(
              angle: _tilt.value,
              child: Transform.scale(scale: _scale.value, child: child),
            ),
          );
        },
        child: mark,
      ),
    );
  }
}

/// Khóa chữ thương hiệu chuẩn 6 Master Boards: **"Hoa Nắng School"** (Navy `#21365A` + 3 tia nắng vàng)
/// kèm viên thuốc xanh lá nhạt **`Mầm Non`** (`#C8F28A` / `#1B5E2C`).
class HoaNangLogoLockup extends StatelessWidget {
  const HoaNangLogoLockup({
    super.key,
    this.title,
    this.titleSize,
    this.pillLabel,
    this.showRays = true,
    this.compact = false,
  });

  final String? title;
  final double? titleSize;
  final String? pillLabel;
  final bool showRays;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? AppPalette.darkText : AppPalette.ink;
    final pillBg = isDark ? AppPalette.darkBrandContainer : AppPalette.brandContainer;
    final pillFg = isDark ? AppPalette.darkBrandGreen : AppPalette.onBrandContainer;
    final effectiveSize = titleSize ?? (compact ? 17.0 : 28.0);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final effectiveTitle = title ?? l10n?.appName ?? PureL10n.pCoreAppName();
    final effectivePill = pillLabel ?? l10n?.authBrandPillPreschool ?? PureL10n.pCoreBrandPillPreschool();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                effectiveTitle,
                textAlign: compact ? TextAlign.start : TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: effectiveSize,
                  height: 1.18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: titleColor,
                ),
              ),
            ),
            if (showRays) ...[
              const SizedBox(width: 2),
              ExcludeSemantics(
                child: SizedBox(
                  width: compact ? 13 : 18,
                  height: compact ? 13 : 18,
                  child: const CustomPaint(painter: _SunRaysPainter(color: AppPalette.sun)),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: compact ? 3 : 6),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : effectiveSize * 0.62,
            vertical: compact ? 2 : AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: AppRadius.chip,
            border: isDark ? Border.all(color: AppPalette.sproutLime.withValues(alpha: 0.35)) : null,
          ),
          child: Text(
            effectivePill,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: compact ? 11.5 : (effectiveSize * 0.56).clamp(13.0, 17.0),
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: pillFg,
            ),
          ),
        ),
      ],
    );
  }
}

class _SunRaysPainter extends CustomPainter {
  const _SunRaysPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(2, 6), const Offset(5, 1), p)
      ..drawLine(const Offset(6, 9), const Offset(13, 4), p)
      ..drawLine(const Offset(8, 14), const Offset(15, 13), p);
  }

  @override
  bool shouldRepaint(covariant _SunRaysPainter old) => old.color != color;
}
