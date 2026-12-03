import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Các dáng biểu cảm chuẩn của mascot nguyên bản "Nắng" (Spec §7.2 & §7.3).
enum HnMascotPose { idle, wave, read, calendar, letter, sleep, patient, support, privacy }

/// Widget hiển thị mascot nguyên bản "Nắng" dạng vector phẳng 2D (`viewBox 0 0 256 256`).
///
/// Hỗ trợ chuyển động chào đàn hồi nhẹ lúc xuất hiện ([animateEntrance]) và phản hồi nhún vẫy vui nhộn
/// khi người dùng chạm vào ([interactive]), luôn tôn trọng chế độ giảm chuyển động và semantics.
class HnMascot extends StatefulWidget {
  const HnMascot({
    super.key,
    this.pose = HnMascotPose.idle,
    this.size = AppSizes.mascotAuth,
    this.semanticLabel,
    this.animateEntrance = false,
    this.interactive = false,
  });

  final HnMascotPose pose;
  final double size;
  final String? semanticLabel;
  final bool animateEntrance;
  final bool interactive;

  /// Ánh xạ 1:1 giữa dáng mascot và tài nguyên SVG đã duyệt trong [AppAssets].
  static String assetFor(HnMascotPose pose) => switch (pose) {
    HnMascotPose.idle => AppAssets.mascotSun,
    HnMascotPose.wave => AppAssets.mascotWave,
    HnMascotPose.read => AppAssets.illustrationEmptyCare,
    HnMascotPose.calendar => AppAssets.mascotCalendar,
    HnMascotPose.letter => AppAssets.illustrationEmptyChat,
    HnMascotPose.sleep => AppAssets.mascotSleep,
    HnMascotPose.patient => AppAssets.illustrationOffline,
    HnMascotPose.support => AppAssets.illustrationError,
    HnMascotPose.privacy => AppAssets.mascotPrivacy,
  };

  @override
  State<HnMascot> createState() => _HnMascotState();
}

class _HnMascotState extends State<HnMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _tilt;
  late final Animation<double> _hop;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.wave);
    _tilt = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 0.09).chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.09, end: -0.07).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 34,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.07, end: 0.03).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.03, end: 0.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 18,
      ),
    ]).animate(_controller);
    _hop = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: -7.0).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -7.0, end: 1.5).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 37,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.5, end: 0.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
    ]).animate(_controller);
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.92, end: 1.06).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.06, end: 0.98).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.98, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
    ]).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.animateEntrance && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerWave() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    AppHaptics.selection();
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final svg = AppSvg(
      asset: HnMascot.assetFor(widget.pose),
      size: widget.size,
      fallbackIcon: Icons.wb_sunny_rounded,
      label: widget.semanticLabel,
    );

    if (!widget.animateEntrance && !widget.interactive) return svg;

    final animated = AnimatedBuilder(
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
      child: svg,
    );

    if (!widget.interactive) return animated;
    return Semantics(
      button: widget.semanticLabel != null,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel == null,
      child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: _triggerWave, child: animated),
    );
  }
}
