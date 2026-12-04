// Lucian UX/UI Prompt #095 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#095

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';
import 'app_readable_text.dart';
import 'lucian_rolling_metric.dart';

/// Một cột dữ liệu trong biểu đồ [LucianMorphBarChart] (#095).
class LucianBarDatum {
  const LucianBarDatum({
    required this.shortLabel,
    required this.fullLabel,
    required this.value,
    required this.formattedValue,
    this.deltaText,
    this.isDown = false,
  });

  final String shortLabel;
  final String fullLabel;
  final double value;
  final String formattedValue;
  final String? deltaText;
  final bool isDown;
}

/// Biểu đồ cột biến hình có đường trung bình & ghim cột chuẩn **Lucian #095**:
/// chạm vào một cột để tô sáng cột đó, làm dịu các cột khác (`0.48`) và tự cập nhật
/// tiêu đề + số liệu lớn ([LucianRollingMetric]) theo giá trị cột đang chọn.
class LucianMorphBarChart extends StatefulWidget {
  const LucianMorphBarChart({
    super.key,
    required this.title,
    required this.summaryValueText,
    required this.bars,
    this.summaryDeltaText,
    this.summaryIsDown = false,
    this.averageLabel = 'TB',
  });

  final String title;
  final String summaryValueText;
  final List<LucianBarDatum> bars;
  final String? summaryDeltaText;
  final bool summaryIsDown;
  final String averageLabel;

  @override
  State<LucianMorphBarChart> createState() => _LucianMorphBarChartState();
}

class _LucianMorphBarChartState extends State<LucianMorphBarChart> {
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  int? _pinned;

  void _togglePin(int index) {
    AppHaptics.selection();
    setState(() => _pinned = _pinned == index ? null : index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bars.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final validPinned = _pinned != null && _pinned! < widget.bars.length ? _pinned : null;
    final activeBar = validPinned == null ? null : widget.bars[validPinned];
    final headerLabel = activeBar?.fullLabel ?? widget.title;
    final headerValue = activeBar?.formattedValue ?? widget.summaryValueText;
    final headerDelta = activeBar?.deltaText ?? widget.summaryDeltaText;
    final headerDown = activeBar?.isDown ?? widget.summaryIsDown;

    final maxVal = math.max(1.0, widget.bars.map((b) => b.value).fold<double>(0, math.max));
    final meanVal = widget.bars.map((b) => b.value).fold<double>(0, (a, b) => a + b) / widget.bars.length;
    final avgFrac = (meanVal / maxVal).clamp(0.0, 1.0);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                headerLabel,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
              ),
              if (headerDelta != null && headerDelta.isNotEmpty)
                Text(
                  headerDelta,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: headerDown ? sem.danger : sem.success,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: LucianRollingMetric(
              value: headerValue,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 156,
            child: LayoutBuilder(
              builder: (context, box) {
                final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.2);
                final labelHeight = 24.0 * textScale;
                final plotH = math.max(36.0, box.maxHeight - labelHeight);
                final avgBottom = labelHeight + avgFrac * plotH;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: avgBottom,
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomPaint(
                              size: const Size(double.infinity, 1.5),
                              painter: _DashedLinePainter(color: scheme.primary.withValues(alpha: 0.7)),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(5)),
                            child: Text(
                              widget.averageLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 28),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < widget.bars.length; i++)
                            Expanded(
                              child: _BarColumn(
                                bar: widget.bars[i],
                                heightFraction: (widget.bars[i].value / maxVal).clamp(0.05, 1.0),
                                plotHeight: plotH,
                                isLast: i == widget.bars.length - 1,
                                isActive: validPinned == i,
                                dimmed: validPinned != null && validPinned != i,
                                reducedMotion: reducedMotion,
                                spring: _spring,
                                onTap: () => _togglePin(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.bar,
    required this.heightFraction,
    required this.plotHeight,
    required this.isLast,
    required this.isActive,
    required this.dimmed,
    required this.reducedMotion,
    required this.spring,
    required this.onTap,
  });

  final LucianBarDatum bar;
  final double heightFraction;
  final double plotHeight;
  final bool isLast;
  final bool isActive;
  final bool dimmed;
  final bool reducedMotion;
  final Curve spring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final barHeight = (plotHeight * heightFraction).clamp(8.0, plotHeight);

    return Semantics(
      button: true,
      selected: isActive,
      label: '${bar.fullLabel}: ${bar.formattedValue}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedOpacity(
                    opacity: dimmed ? 0.48 : 1.0,
                    duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 220),
                    child: AnimatedContainer(
                      duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 620),
                      curve: spring,
                      height: barHeight,
                      decoration: BoxDecoration(
                        gradient: isLast && !isActive
                            ? LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [tactile.heroStart, tactile.heroEnd],
                              )
                            : null,
                        color: isActive ? scheme.primary : (isLast ? null : scheme.surfaceContainerHighest),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4)),
                        border: isActive
                            ? Border.all(color: scheme.onPrimary.withValues(alpha: 0.4), width: 1.5)
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AppReadableText(
                bar.shortLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
                  color: isActive ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                singleLineOnly: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset((x + 4).clamp(0, size.width), 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
