import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Thanh tiến độ gradient lục bảo có chuyển động dâng mượt lúc hiển thị lần đầu (Sunlit Meadow v4.0).
///
/// NOTE: Chỉ truyền [value] (0.0..1.0) khi có tổng số bản ghi thật từ dữ liệu máy chủ;
/// tuyệt đối không giả phần trăm tiến độ khi chưa biết tổng.
class HnProgressBar extends StatefulWidget {
  const HnProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.height = AppSizes.progressHeight,
    this.fillColor,
  });

  final double value;
  final String? semanticLabel;
  final double height;
  final Color? fillColor;

  @override
  State<HnProgressBar> createState() => _HnProgressBarState();
}

class _HnProgressBarState extends State<HnProgressBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 560));
    _progress = Tween<double>(
      begin: 0.0,
      end: widget.value.clamp(0.0, 1.0),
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
  void didUpdateWidget(covariant HnProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.value.clamp(0.0, 1.0);
    if ((next - oldWidget.value.clamp(0.0, 1.0)).abs() < 0.0001) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _progress = AlwaysStoppedAnimation<double>(next);
      _controller.value = 1.0;
    } else {
      _progress = Tween<double>(
        begin: _progress.value,
        end: next,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    final clamped = widget.value.clamp(0.0, 1.0);
    final barColor = widget.fillColor ?? tactile.progressFill;
    final highlightColor = widget.fillColor == null
        ? tactile.progressHighlight
        : Color.alphaBlend(Colors.white.withValues(alpha: 0.34), barColor);

    return Semantics(
      label: widget.semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(color: tactile.progressTrack, borderRadius: AppRadius.chip),
        clipBehavior: Clip.antiAlias,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final factor = _progress.value.clamp(0.0, 1.0);
            return Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: factor,
                child: Container(
                  height: widget.height,
                  decoration: BoxDecoration(color: barColor, borderRadius: AppRadius.chip),
                  padding: const EdgeInsets.fromLTRB(7, 3, 7, 0),
                  alignment: Alignment.topCenter,
                  child: factor > 0.08
                      ? Container(
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: highlightColor.withValues(alpha: 0.85),
                            borderRadius: AppRadius.chip,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Thẻ chọn mềm mại chuẩn Sunlit Meadow v4.0: viền nổi sáng khi chọn, bóng đổ dịu và chuyển màu mượt.
class HnSelectionCard extends StatelessWidget {
  const HnSelectionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final activeBorder = isDark ? AppPalette.darkActionStrong : AppPalette.macawBlue;
    final activeLip = isDark ? const Color(0xFF0E6894) : AppPalette.macawDepth;
    final borderColor = selected ? activeBorder : tactile.outlineSubtle;
    final lipColor = selected ? activeLip : tactile.secondaryDepth;
    final bgColor = selected ? scheme.secondaryContainer : scheme.surface;

    return Semantics(
      button: true,
      selected: selected,
      label: subtitle == null ? title : '$title, $subtitle',
      child: AnimatedContainer(
        duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.selection,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.card,
          border: Border.all(color: borderColor, width: AppSizes.borderWidth),
          boxShadow: [BoxShadow(color: lipColor, offset: const Offset(0, 3))],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.card,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    AppHaptics.selection();
                    onTap!();
                  },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.sm)],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AnimatedScale(
                      scale: selected ? 1.08 : 1.0,
                      duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.selection,
                      curve: Curves.easeOutBack,
                      child: Icon(
                        selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: selected ? activeBorder : tactile.outlineInteractive,
                        size: AppSizes.icon,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
