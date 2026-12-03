// Lucian UX/UI Prompt #324 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#324

import 'package:flutter/material.dart';

/// Hiệu ứng chuyển trang đẩy ngăn xếp chuẩn **Lucian #324** (`Push navigation stack`):
/// màn hình mới trượt vào từ bên phải theo đường cong `cubic-bezier(.3, .9, .3, 1)` trong khi
/// màn hình phía dưới lùi nhẹ `-30%` sang trái và phủ lớp tối dịu `12%` tạo chiều sâu rõ nét.
/// Tự động tắt chuyển động khi bật `MediaQuery.disableAnimationsOf(context)`.
class LucianPushPageTransitionsBuilder extends PageTransitionsBuilder {
  const LucianPushPageTransitionsBuilder();

  static const Curve _curve = Cubic(0.3, 0.9, 0.3, 1.0);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final primary = CurvedAnimation(parent: animation, curve: _curve, reverseCurve: _curve.flipped);
    final secondary = CurvedAnimation(parent: secondaryAnimation, curve: _curve, reverseCurve: _curve.flipped);
    final textDirection = Directionality.of(context);

    final incomingOffset = Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(primary);
    final outgoingOffset = Tween<Offset>(begin: Offset.zero, end: const Offset(-0.30, 0.0)).animate(secondary);

    return SlideTransition(
      position: outgoingOffset,
      textDirection: textDirection,
      child: AnimatedBuilder(
        animation: secondary,
        builder: (context, inner) {
          final dim = (secondary.value * 0.12).clamp(0.0, 0.12);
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
