import 'package:flutter/material.dart';

/// Kiểu chữ chuẩn tiếng Việt theo Hoa Nắng Visual System v2, Apple HIG và `mobile-uiux-pro-max`.
///
/// Đảm bảo mọi kiểu chữ đạt ngưỡng dễ đọc tối thiểu `>= 12pt` (`TYP-MIN`) và không khóa cứng
/// màu chữ sáng/tối để tự động kế thừa từ `AppTheme.lightTheme` / `AppTheme.darkTheme`.
abstract final class AppTextStyles {
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.25,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    height: 1.35,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Nhãn phân mục in hoa (`.card-kicker` / `.eyebrow` — chuẩn `12pt` legibility floor).
  static const TextStyle kicker = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.8,
    height: 1.25,
  );

  /// Chữ số thống kê thẳng hàng cột (`tabularFigures`) cho thẻ tổng quan & học phí.
  static const TextStyle metricValue = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
