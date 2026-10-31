/// Hệ thống kích thước, lưới khoảng cách 8pt/4pt và bán kính bo góc chuẩn Apple HIG.
abstract final class AppSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // --- Bán kính bo góc phân cấp (Chip → Input/Button → Card → Hero) ---
  static const double radiusSm = 10.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 24.0;

  // --- Chiều cao vùng chạm tối thiểu (Accessibility ≥ 44pt Apple HIG / 48dp Material) ---
  static const double minTapTarget = 48.0;
}
