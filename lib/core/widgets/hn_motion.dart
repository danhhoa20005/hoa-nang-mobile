import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/hoa_nang_kit_assets.dart';
import '../theme/app_colors.dart';
import 'async_content.dart';

/// Chủ đề nền bình minh theo vai trò cho [HnSunlitBackdrop].
enum HnBackdropTone { dawn, parent, teacher }

/// Hiệu ứng xuất hiện nối tiếp (staggered spring reveal) tối ưu GPU và an toàn cho test.
///
/// NOTE: Trì hoãn được biểu diễn bằng [Interval] trên một [AnimationController] duy nhất
/// (không tạo `Timer` rời), nên hủy gọn khi dispose, tuân thủ `disableAnimationsOf(context)`
/// và luôn kết thúc hữu hạn (`<= 650ms`) cho `pumpAndSettle`.
class HnStaggerReveal extends StatefulWidget {
  const HnStaggerReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.stepMs = 55,
    this.durationMs = 380,
    this.slideY = 16,
  });

  final Widget child;
  final int index;
  final int stepMs;
  final int durationMs;
  final double slideY;

  @override
  State<HnStaggerReveal> createState() => _HnStaggerRevealState();
}

class _HnStaggerRevealState extends State<HnStaggerReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _slide;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index * widget.stepMs).clamp(0, 280);
    final totalMs = delayMs + widget.durationMs;
    final beginFraction = totalMs == 0 ? 0.0 : delayMs / totalMs;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(beginFraction, 1.0, curve: Curves.easeOutCubic),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(beginFraction, (beginFraction + 0.65 * (1 - beginFraction)).clamp(0.0, 1.0)),
      ),
    );
    _slide = Tween<double>(begin: widget.slideY, end: 0.0).animate(curve);
    _scale = Tween<double>(begin: 0.975, end: 1.0).animate(curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context) || AsyncContentTransitionScope.shouldSuppressStagger(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) ||
        AsyncContentTransitionScope.shouldSuppressStagger(context) ||
        _controller.isCompleted) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isCompleted) return child!;
        final matrix = Matrix4.translationValues(0, _slide.value, 0)
          ..multiply(Matrix4.diagonal3Values(_scale.value, _scale.value, 1.0));
        return FadeTransition(
          opacity: _opacity,
          child: Transform(transform: matrix, alignment: Alignment.center, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Nền đầu trang minh họa bầu trời tán lá & ông mặt trời thật (`light_cartoon` / `dark_cartoon`)
/// hòa mượt vào nền trang bằng dải chuyển sắc dịu và họa tiết lặp seamless.
class HnSunlitBackdrop extends StatefulWidget {
  const HnSunlitBackdrop({super.key, required this.height, this.tone = HnBackdropTone.dawn});

  final double height;
  final HnBackdropTone tone;

  @override
  State<HnSunlitBackdrop> createState() => _HnSunlitBackdropState();
}

class _HnSunlitBackdropState extends State<HnSunlitBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bloomOpacity;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _bloomOpacity = Tween<double>(
      begin: 0.45,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    final (Color topStart, Color topEnd) = switch ((widget.tone, isDark)) {
      (HnBackdropTone.dawn, false) => (AppPalette.backdropDawnStart, AppPalette.backdropDawnEnd),
      (HnBackdropTone.dawn, true) => (AppPalette.darkBackdropDawnStart, AppPalette.darkBackdropDawnEnd),
      (HnBackdropTone.parent, false) => (AppPalette.backdropParentStart, AppPalette.backdropParentEnd),
      (HnBackdropTone.parent, true) => (AppPalette.darkBackdropParentStart, AppPalette.darkBackdropParentEnd),
      (HnBackdropTone.teacher, false) => (AppPalette.backdropTeacherStart, AppPalette.backdropTeacherEnd),
      (HnBackdropTone.teacher, true) => (AppPalette.darkBackdropTeacherStart, AppPalette.darkBackdropTeacherEnd),
    };

    final patternAsset = switch (widget.tone) {
      HnBackdropTone.parent => HoaNangKitAssets.patternFlower,
      HnBackdropTone.teacher => HoaNangKitAssets.patternSprout,
      HnBackdropTone.dawn => HoaNangKitAssets.patternCloud,
    };
    final sceneAsset = isDark ? HoaNangKitAssets.bgDarkCartoon : HoaNangKitAssets.bgLightCartoon;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: FadeTransition(
            opacity: _bloomOpacity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [topStart, topEnd, scaffoldBg],
                      stops: const [0.0, 0.58, 1.0],
                    ),
                  ),
                ),
                // Ảnh minh họa tán cây xanh & mặt trời cười góc trên từ 05_Backgrounds/
                Image.asset(
                  sceneAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  opacity: isDark
                      ? const AlwaysStoppedAnimation<double>(0.50)
                      : const AlwaysStoppedAnimation<double>(0.44),
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
                AppPatternOverlay(patternAsset: patternAsset, opacity: 0.16, scale: 3.6),
                // Lớp màn hòa chuyển xuống nền trang để giữ độ tương phản chữ tiêu đề >= 9:1.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        scaffoldBg.withValues(alpha: isDark ? 0.12 : 0.14),
                        scaffoldBg.withValues(alpha: isDark ? 0.35 : 0.42),
                        scaffoldBg,
                      ],
                      stops: const [0.0, 0.62, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
