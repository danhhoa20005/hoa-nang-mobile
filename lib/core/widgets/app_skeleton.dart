import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Khung xương (skeleton) khi tải dữ liệu, giữ bố cục ổn định.
///
/// PERFORMANCE: một AnimationController cho cả khối; tắt animation khi hệ
/// điều hành bật Reduced Motion (MediaQuery.disableAnimations).
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.lines = 3, this.showAvatar = true, this.itemCount = 3});

  final int lines;
  final bool showAvatar;
  final int itemCount;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      excludeSemantics: true,
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
        child: Column(
          children: List.generate(
            widget.itemCount,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _SkeletonCard(color: base, lines: widget.lines, showAvatar: widget.showAvatar),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.color, required this.lines, required this.showAvatar});

  final Color color;
  final int lines;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    Widget bar(double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 12,
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      ),
    );
    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showAvatar) ...[
            Container(
              width: AppSizes.avatarMd,
              height: AppSizes.avatarMd,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(lines, (i) => bar(i == 0 ? 0.6 : (i.isEven ? 0.8 : 0.95))),
            ),
          ),
        ],
      ),
    );
  }
}
