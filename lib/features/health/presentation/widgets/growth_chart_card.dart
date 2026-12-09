import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../students/domain/entities/student.dart';

enum _GrowthMetric { height, weight }

/// Biểu đồ tăng trưởng đơn giản vẽ bằng [CustomPainter], không dùng package ngoài.
///
/// NOTE: Chỉ hiển thị nguyên trạng số liệu chiều cao/cân nặng theo thời gian;
/// tuyệt đối không tính hay đưa ra chẩn đoán/đánh giá y tế tự động.
class GrowthChartCard extends StatefulWidget {
  const GrowthChartCard({super.key, required this.records});

  final List<GrowthRecord> records;

  @override
  State<GrowthChartCard> createState() => _GrowthChartCardState();
}

class _GrowthChartCardState extends State<GrowthChartCard> {
  _GrowthMetric _metric = _GrowthMetric.height;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final points = _extractPoints();

    if (widget.records.isEmpty) {
      return AppCard(
        child: Text(
          l10n.healthGrowthEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    final metricLabel = _metric == _GrowthMetric.height ? l10n.healthGrowthSeriesHeight : l10n.healthGrowthSeriesWeight;
    final summary = points
        .map((p) => '${p.dateLabel}: ${p.value.toStringAsFixed(1)} ${_metric == _GrowthMetric.height ? 'cm' : 'kg'}')
        .join(', ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HnSegmentedTabs<_GrowthMetric>(
            options: [
              HnSegmentOption<_GrowthMetric>(
                value: _GrowthMetric.height,
                label: l10n.healthHeightLabel,
                icon: Icons.height_rounded,
              ),
              HnSegmentOption<_GrowthMetric>(
                value: _GrowthMetric.weight,
                label: l10n.healthWeightLabel,
                icon: Icons.monitor_weight_outlined,
              ),
            ],
            selected: _metric,
            onChanged: (next) => setState(() => _metric = next),
          ),
          const SizedBox(height: AppSpacing.md),
          if (points.isEmpty)
            Text(
              l10n.healthGrowthEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else ...[
            Semantics(
              label: l10n.healthGrowthChartSemantics(metricLabel, points.length, summary),
              excludeSemantics: true,
              child: SizedBox(
                height: 180,
                width: double.infinity,
                child: CustomPaint(
                  painter: GrowthChartPainter(
                    points: points,
                    lineColor: theme.colorScheme.primary,
                    gridColor: theme.colorScheme.outlineVariant,
                    labelColor: theme.colorScheme.onSurfaceVariant,
                    surfaceColor: theme.colorScheme.surface,
                  ),
                ),
              ),
            ),
            if (points.length == 1) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.healthGrowthSinglePointNote,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final point in points.reversed.take(4))
                  Text(
                    '${point.dateLabel}: ${point.value.toStringAsFixed(1)} ${_metric == _GrowthMetric.height ? 'cm' : 'kg'}',
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<GrowthChartPoint> _extractPoints() {
    final locale = Localizations.localeOf(context).languageCode;
    final result = <GrowthChartPoint>[];
    for (final r in widget.records) {
      final value = _metric == _GrowthMetric.height ? r.heightCm : r.weightKg;
      if (value == null) continue;
      final trimmedMonth = r.month.trim();
      final label = r.date != null
          ? Formatters.date(r.date, locale)
          : (trimmedMonth.isNotEmpty ? Formatters.period(trimmedMonth) : '—');
      final shortLabel = r.date != null ? '${r.date!.month}/${r.date!.year % 100}' : _shortPeriod(trimmedMonth);
      result.add(GrowthChartPoint(dateLabel: label, shortLabel: shortLabel, value: value));
    }
    return result;
  }

  static String _shortPeriod(String rawMonth) {
    if (rawMonth.isEmpty) return '—';
    final parts = rawMonth.split('-');
    if (parts.length == 2 && parts[0].length == 4 && parts[1].length == 2) {
      final monthNum = int.tryParse(parts[1]);
      return '${monthNum ?? parts[1]}/${parts[0].substring(2)}';
    }
    return Formatters.period(rawMonth);
  }
}

/// Điểm dữ liệu bất biến cho [GrowthChartPainter] hỗ trợ so sánh giá trị trong `shouldRepaint`.
@immutable
class GrowthChartPoint {
  const GrowthChartPoint({required this.dateLabel, required this.shortLabel, required this.value});

  final String dateLabel;
  final String shortLabel;
  final double value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrowthChartPoint &&
          other.dateLabel == dateLabel &&
          other.shortLabel == shortLabel &&
          other.value == value;

  @override
  int get hashCode => Object.hash(dateLabel, shortLabel, value);
}

/// Painter vẽ đường biểu đồ tăng trưởng (tách tên công khai phục vụ unit test `shouldRepaint`).
class GrowthChartPainter extends CustomPainter {
  const GrowthChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.surfaceColor,
  });

  final List<GrowthChartPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const leftPad = 40.0;
    const rightPad = 14.0;
    const topPad = 12.0;
    const bottomPad = 24.0;
    final chartWidth = math.max(1.0, size.width - leftPad - rightPad);
    final chartHeight = math.max(1.0, size.height - topPad - bottomPad);

    final values = points.map((p) => p.value).toList(growable: false);
    final rawMin = values.reduce(math.min);
    final rawMax = values.reduce(math.max);
    final spread = (rawMax - rawMin).abs();
    final pad = spread < 0.5 ? 2.0 : spread * 0.18;
    final minVal = math.max(0.0, rawMin - pad);
    final maxVal = rawMax + pad;
    final range = math.max(0.1, maxVal - minVal);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var i = 0; i < 3; i++) {
      final ratio = i / 2;
      final y = topPad + chartHeight * ratio;
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartWidth, y), gridPaint);
      final axisVal = maxVal - range * ratio;
      _drawText(
        canvas: canvas,
        text: axisVal.toStringAsFixed(0),
        offset: Offset(0, y - 7),
        maxWidth: leftPad - 6,
        align: TextAlign.right,
      );
    }

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1 ? leftPad + chartWidth / 2 : leftPad + (chartWidth * i / (points.length - 1));
      final normalized = (points[i].value - minVal) / range;
      final y = topPad + chartHeight * (1 - normalized);
      offsets.add(Offset(x, y));
    }

    if (offsets.length > 1) {
      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        path.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    final dotFill = Paint()..color = lineColor;
    final dotCenter = Paint()..color = surfaceColor;
    for (var i = 0; i < offsets.length; i++) {
      final pt = offsets[i];
      canvas
        ..drawCircle(pt, 5, dotFill)
        ..drawCircle(pt, 2.2, dotCenter);
      if (i == 0 || i == offsets.length - 1 || offsets.length <= 5) {
        _drawText(
          canvas: canvas,
          text: points[i].shortLabel,
          offset: Offset(pt.dx - 22, topPad + chartHeight + 6),
          maxWidth: 44,
          align: TextAlign.center,
        );
      }
    }
  }

  void _drawText({
    required Canvas canvas,
    required String text,
    required Offset offset,
    required double maxWidth,
    required TextAlign align,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          color: labelColor,
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant GrowthChartPainter oldDelegate) {
    // PERFORMANCE: So sánh sâu theo giá trị từng điểm thay vì reference list để
    // tránh vẽ lại thừa mỗi lần build; đồng thời kiểm tra đủ cả surfaceColor.
    return !listEquals(oldDelegate.points, points) ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}
