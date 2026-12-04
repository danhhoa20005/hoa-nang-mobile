// Lucian UX/UI Prompt #324 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#324

import 'package:flutter/material.dart';

/// Hiệu ứng chuyển trang đẩy ngăn xếp chuẩn **Lucian #324** (`Push navigation stack`):
/// màn hình mới trượt vào từ bên phải theo đường cong `cubic-bezier(.3, .9, .3, 1)` trong khi
/// màn hình phía dưới lùi nhẹ `-30%` sang trái và phủ lớp tối dịu `12%` tạo chiều sâu rõ nét.
/// Tự động tắt chuyển động khi bật `MediaQuery.disableAnimationsOf(context)`.
class LucianPushPageTransitionsBuilder extends PageTransitionsBuilder {
  const LucianPushPageTransitionsBuilder();

  static const Curve _curve = Cubic(0.3, 0.9, 0.3, 1.0);
  static final Animatable<Offset> _incomingTween = Tween<Offset>(
    begin: const Offset(1.0, 0.0),
    end: Offset.zero,
  ).chain(CurveTween(curve: _curve));
  static final Animatable<Offset> _outgoingTween = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(-0.30, 0.0),
  ).chain(CurveTween(curve: _curve));
  static final Animatable<double> _dimTween = Tween<double>(begin: 0.0, end: 0.12).chain(CurveTween(curve: _curve));

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final textDirection = Directionality.of(context);
    final incomingOffset = animation.drive(_incomingTween);
    final outgoingOffset = secondaryAnimation.drive(_outgoingTween);
    final dimAnim = secondaryAnimation.drive(_dimTween);

    return SlideTransition(
      position: outgoingOffset,
      textDirection: textDirection,
      child: AnimatedBuilder(
        animation: dimAnim,
        builder: (context, inner) {
          final dim = dimAnim.value.clamp(0.0, 0.12);
          if (dim <= 0.001) return inner!;
          return Stack(
            fit: StackFit.passthrough,
            children: [
              inner!,
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(color: Colors.black.withValues(alpha: dim)),
                ),
              ),
            ],
          );
        },
        child: SlideTransition(position: incomingOffset, textDirection: textDirection, child: child),
      ),
    );
  }
}
