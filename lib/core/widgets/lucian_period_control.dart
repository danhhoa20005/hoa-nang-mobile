// Lucian UX/UI Prompt #047 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#047

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';
import 'app_readable_text.dart';
import 'hn_segmented_tabs.dart';
import 'lucian_rolling_metric.dart';

/// Một kỳ dữ liệu cho biểu đồ phân đoạn [LucianPeriodControl] (#047).
class LucianPeriodSeries {
  const LucianPeriodSeries({
    required this.key,
    required this.label,
    required this.caption,
    required this.valueText,
    required this.points,
    this.deltaText,
    this.isDown = false,
  });

  final String key;
  final String label;
  final String caption;
  final String valueText;
  final List<double> points;
  final String? deltaText;
  final bool isDown;
}

/// Hình học trục số thực (gốc `0` trung thực, không tự bịa điểm hoặc nâng đáy dương giả) cho [LucianPeriodControl] (`KX-07`).
@immutable
class LucianTrendGeometry {
  const LucianTrendGeometry({
    required this.values,
    required this.offsets,
    required this.zeroY,
    required this.minVal,
    required this.maxVal,
  });

  static const double topPad = 12.0;
  static const double bottomPad = 12.0;
  static const double leftPad = 6.0;
  static const double rightPad = 8.0;

  final List<double> values;
  final List<Offset> offsets;
  final double zeroY;
  final double minVal;
  final double maxVal;

  bool get hasNegative => minVal < 0.0;

  static List<double> cleanPoints(List<double> raw) => [
    for (final v in raw)
      if (v.isFinite) v,
  ];

  static LucianTrendGeometry compute(List<double> rawPoints, Size size) {
    final values = cleanPoints(rawPoints);
    final plotW = math.max(1.0, size.width - leftPad - rightPad);
    final plotH = math.max(1.0, size.height - topPad - bottomPad);
    final minVal = values.isEmpty ? 0.0 : math.min(0.0, values.reduce(math.min));
    final maxVal = values.isEmpty ? 0.0 : math.max(0.0, values.reduce(math.max));
    final span = maxVal - minVal;

    double mapY(double v) {
      if (span <= 0.0) return size.height - bottomPad;
      return (size.height - bottomPad) - ((v - minVal) / span) * plotH;
    }

    final zeroY = mapY(0.0);
    final offsets = switch (values.length) {
      0 => const <Offset>[],
      1 => <Offset>[Offset(leftPad + plotW / 2, mapY(values.first))],
      _ => <Offset>[
        for (var i = 0; i < values.length; i++) Offset(leftPad + (i * plotW) / (values.length - 1), mapY(values[i])),
      ],
    };

    return LucianTrendGeometry(values: values, offsets: offsets, zeroY: zeroY, minVal: minVal, maxVal: maxVal);
  }
}

/// Khối chọn kỳ kèm chỉ số cuộn số & đường xu hướng mượt Catmull-Rom chuẩn **Lucian #047**:
/// - Không bịa điểm dự phòng khi `< 2` điểm dữ liệu (`KX-07`).
/// - Giá trị `0` nằm đúng trên trục gốc `0`; giá trị âm đi xuyên xuống dưới trục `0`.
class LucianPeriodControl extends StatefulWidget {
  const LucianPeriodControl({super.key, required this.series, this.initialIndex = 0, this.onChanged});

  final List<LucianPeriodSeries> series;
  final int initialIndex;
  final ValueChanged<int>? onChanged;

  @override
  State<LucianPeriodControl> createState() => _LucianPeriodControlState();
}

class _LucianPeriodControlState extends State<LucianPeriodControl> {
  late int _selected;
  late List<double> _prevPoints;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialIndex.clamp(0, widget.series.isEmpty ? 0 : widget.series.length - 1);
    _prevPoints = widget.series.isEmpty
        ? const <double>[]
        : LucianTrendGeometry.cleanPoints(widget.series[_selected].points);
  }

  @override
  void didUpdateWidget(covariant LucianPeriodControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected >= widget.series.length && widget.series.isNotEmpty) {
      _selected = 0;
    }
  }

  void _pick(int next) {
    if (next == _selected || next < 0 || next >= widget.series.length) return;
    AppHaptics.selection();
    setState(() {
      _prevPoints = LucianTrendGeometry.cleanPoints(widget.series[_selected].points);
      _selected = next;
    });
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.series.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final localeCode = Localizations.maybeLocaleOf(context)?.languageCode;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final current = widget.series[_selected];
    final targetPoints = LucianTrendGeometry.cleanPoints(current.points);
    final emptyTrendLabel = l10n?.commonInsufficientTrendData ?? PureL10n.pCoreInsufficientTrendData(localeCode);
    final singlePointLabel = l10n?.commonSinglePointTrendNote ?? PureL10n.pCoreSinglePointTrendNote(localeCode);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HnSegmentedTabs<int>(
            options: [
              for (var i = 0; i < widget.series.length; i++)
                HnSegmentOption<int>(value: i, label: widget.series[i].label),
            ],
            selected: _selected,
            onChanged: _pick,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            current.caption,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LucianRollingMetric(
                value: current.valueText,
                maxLines: 2,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              if (current.deltaText != null && current.deltaText!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: (current.isDown ? sem.danger : sem.success).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        current.isDown ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                        size: 13,
                        color: current.isDown ? sem.danger : sem.success,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        current.deltaText!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: current.isDown ? sem.danger : sem.success,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label:
                '${current.caption}: ${current.valueText}'
                '${current.deltaText != null && current.deltaText!.isNotEmpty ? ' (${current.deltaText})' : ''}',
            excludeSemantics: true,
            child: targetPoints.isEmpty
                ? Container(
                    key: const ValueKey('lucian-period-empty-trend'),
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 72),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: context.tactile.outlineSubtle),
                    ),
                    alignment: Alignment.centerLeft,
                    child: AppReadableText(
                      emptyTrendLabel,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      preferSingleLine: false,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        key: ValueKey(
                          targetPoints.length == 1 ? 'lucian-period-single-point' : 'lucian-period-trend-plot',
                        ),
                        height: 112,
                        width: double.infinity,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey('trend-${current.key}-${targetPoints.length}'),
                          tween: Tween(begin: 0, end: 1),
                          duration: reducedMotion || _prevPoints.length != targetPoints.length
                              ? Duration.zero
                              : AppDurations.wave,
                          curve: Curves.easeOutQuart,
                          builder: (_, t, _) => CustomPaint(
                            painter: LucianTrendLinePainter(
                              from: _prevPoints.length == targetPoints.length ? _prevPoints : targetPoints,
                              to: targetPoints,
                              t: t,
                              accent: current.isDown ? sem.danger : scheme.primary,
                              negativeAccent: sem.danger,
                              surface: scheme.surface,
                              gridColor: context.tactile.outlineSubtle,
                            ),
                          ),
                        ),
                      ),
                      if (targetPoints.length == 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                          child: Text(
                            singlePointLabel,
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

@visibleForTesting
class LucianTrendLinePainter extends CustomPainter {
  const LucianTrendLinePainter({
    required this.from,
    required this.to,
    required this.t,
    required this.accent,
    required this.negativeAccent,
    required this.surface,
    required this.gridColor,
  });

  final List<double> from;
  final List<double> to;
  final double t;
  final Color accent;
  final Color negativeAccent;
  final Color surface;
  final Color gridColor;

  List<double> interpolatedValues() {
    if (to.isEmpty) return const <double>[];
    return [
      for (var i = 0; i < to.length; i++)
        (from.isEmpty ? to[i] : from[i.clamp(0, from.length - 1)]) +
            (to[i] - (from.isEmpty ? to[i] : from[i.clamp(0, from.length - 1)])) * t,
    ];
  }

  LucianTrendGeometry geometryForSize(Size size) => LucianTrendGeometry.compute(interpolatedValues(), size);

  @override
  void paint(Canvas canvas, Size size) {
    final geo = geometryForSize(size);
    if (geo.offsets.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (final frac in const [0.3, 0.65]) {
      final y = size.height * frac;
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y), Offset((x + 3).clamp(0, size.width), y), gridPaint);
      }
    }

    // Trục gốc 0 luôn được vẽ rõ để phân biệt miền dương / gốc 0 / miền âm (KX-07).
    final zeroPaint = Paint()
      ..color = (geo.hasNegative ? negativeAccent : gridColor).withValues(alpha: geo.hasNegative ? 0.55 : 0.85)
      ..strokeWidth = 1.25;
    canvas.drawLine(Offset(0, geo.zeroY), Offset(size.width, geo.zeroY), zeroPaint);

    final pts = geo.offsets;
    if (pts.length == 1) {
      final single = pts.single;
      if ((single.dy - geo.zeroY).abs() > 0.5) {
        canvas.drawLine(
          Offset(single.dx, geo.zeroY),
          single,
          Paint()
            ..color = accent.withValues(alpha: 0.45)
            ..strokeWidth = 2.0,
        );
      }
      _drawEndpointMarker(canvas, single, geo.values.single < 0 ? negativeAccent : accent);
      return;
    }

    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final a = i > 0 ? pts[i - 1] : pts[i];
      final b = pts[i];
      final c = pts[i + 1];
      final e = i + 2 < pts.length ? pts[i + 2] : c;
      linePath.cubicTo(
        b.dx + (c.dx - a.dx) / 6,
        b.dy + (c.dy - a.dy) / 6,
        c.dx - (e.dx - b.dx) / 6,
        c.dy - (e.dy - b.dy) / 6,
        c.dx,
        c.dy,
      );
    }

    final hasNonZero = geo.values.any((v) => v.abs() > 1e-9);
    if (hasNonZero) {
      final areaPath = Path.from(linePath)
        ..lineTo(pts.last.dx, geo.zeroY)
        ..lineTo(pts.first.dx, geo.zeroY)
        ..close();
      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accent.withValues(alpha: 0.22), accent.withValues(alpha: 0.03)],
        ).createShader(Offset.zero & size);
      canvas.drawPath(areaPath, areaPaint);
    }

    final strokePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    _drawEndpointMarker(canvas, pts.last, geo.values.last < 0 ? negativeAccent : accent);
  }

  void _drawEndpointMarker(Canvas canvas, Offset center, Color markerColor) {
    canvas.drawCircle(center, 9, Paint()..color = markerColor.withValues(alpha: 0.18));
    canvas.drawCircle(center, 5.2, Paint()..color = surface);
    canvas.drawCircle(
      center,
      5.2,
      Paint()
        ..color = markerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );
  }

  @override
  bool shouldRepaint(LucianTrendLinePainter old) =>
      old.t != t || old.accent != accent || old.to != to || old.from != from;
}
