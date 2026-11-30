import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/health/presentation/widgets/growth_chart_card.dart';

void main() {
  group('GrowthChartPainter.shouldRepaint (P3-03)', () {
    const basePoints = [
      GrowthChartPoint(dateLabel: '01/09/2026', shortLabel: '9/26', value: 94.0),
      GrowthChartPoint(dateLabel: '01/11/2026', shortLabel: '11/26', value: 96.5),
    ];

    GrowthChartPainter makePainter({
      List<GrowthChartPoint> points = basePoints,
      Color lineColor = Colors.blue,
      Color gridColor = Colors.grey,
      Color labelColor = Colors.black87,
      Color surfaceColor = Colors.white,
    }) {
      return GrowthChartPainter(
        points: points,
        lineColor: lineColor,
        gridColor: gridColor,
        labelColor: labelColor,
        surfaceColor: surfaceColor,
      );
    }

    test('trả false khi danh sách điểm mới có cùng giá trị và cùng bộ màu', () {
      final prev = makePainter(
        points: [
          const GrowthChartPoint(dateLabel: '01/09/2026', shortLabel: '9/26', value: 94.0),
          const GrowthChartPoint(dateLabel: '01/11/2026', shortLabel: '11/26', value: 96.5),
        ],
      );
      final next = makePainter(
        points: [
          const GrowthChartPoint(dateLabel: '01/09/2026', shortLabel: '9/26', value: 94.0),
          const GrowthChartPoint(dateLabel: '01/11/2026', shortLabel: '11/26', value: 96.5),
        ],
      );
      expect(next.shouldRepaint(prev), isFalse);
    });

    test('trả true khi dữ liệu điểm thay đổi', () {
      final prev = makePainter();
      final next = makePainter(
        points: const [
          GrowthChartPoint(dateLabel: '01/09/2026', shortLabel: '9/26', value: 94.0),
          GrowthChartPoint(dateLabel: '01/11/2026', shortLabel: '11/26', value: 97.0),
        ],
      );
      expect(next.shouldRepaint(prev), isTrue);
    });

    test('trả true khi bất kỳ màu nào thay đổi (kể cả surfaceColor)', () {
      final prev = makePainter();
      expect(makePainter(lineColor: Colors.teal).shouldRepaint(prev), isTrue);
      expect(makePainter(gridColor: Colors.black12).shouldRepaint(prev), isTrue);
      expect(makePainter(labelColor: Colors.white70).shouldRepaint(prev), isTrue);
      expect(makePainter(surfaceColor: Colors.black).shouldRepaint(prev), isTrue);
    });
  });
}
