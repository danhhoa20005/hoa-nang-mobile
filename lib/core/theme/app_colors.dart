import 'package:flutter/material.dart';

/// Bảng màu thiết kế chuẩn Xanh Nước Biển (Ocean Blue — Hoa Nắng Visual System v2)
/// kết hợp Apple HIG 2026 (`dickwu/apple-design-skill`), `mobile-uiux-pro-max` và `flutter-skills`.
abstract final class AppColors {
  // --- 10% Màu chủ đạo Xanh Nước Biển (Ocean Blue — đạt chuẩn tương phản WCAG AA/AAA) ---
  static const Color brandNavy = Color(0xFF082F49); // Deep Ocean Navy
  static const Color brandBlue = Color(0xFF0284C7); // Ocean Blue
  static const Color primary = Color(
    0xFF0369A1,
  ); // Ocean Blue AA (5.92:1 với chữ trắng)
  static const Color primaryDark = Color(0xFF0C4A6E); // Deep Marine Blue
  static const Color primaryLight = Color(0xFFE0F2FE); // Soft Ocean Sky
  static const Color indigo = Color(0xFF0284C7); // Đồng bộ tông Xanh nước biển
  static const Color indigoLight = Color(0xFFE0F2FE);
  static const Color secondary = Color(0xFF0284C7); // Ocean Cyan-Blue đồng nhất
  static const Color secondaryLight = Color(0xFFE0F2FE);
  static const Color accent = Color(0xFFF59E0B); // Điểm nhấn Vàng Hoa Nắng
  static const Color accentLight = Color(0xFFFFF4DF);

  // --- Màu khối Hero Xanh Nước Biển (`.login-presentation` & Hero Cards) ---
  static const Color heroGradientMid = Color(0xFF0284C7);
  static const Color heroShadow = Color(0x220369A1);
  static const Color heroTextMuted = Color(0xFFE0F2FE);

  // --- 60% Màu nền và bề mặt (Giao diện Sáng — Ocean Mist & Pure White) ---
  static const Color background = Color(0xFFF0F7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE6F2FE);
  static const Color border = Color(0xFFCFE4FA);
  static const Color cardShadow = Color(0x120369A1);

  // --- Màu nền và bề mặt (Giao diện Tối — Deep Ocean Night) ---
  static const Color darkPrimary = Color(0xFF38BDF8);
  static const Color darkDanger = Color(0xFFF87171);
  static const Color darkBackground = Color(0xFF07192B);
  static const Color darkSurface = Color(0xFF0F2942);
  static const Color darkSurfaceVariant = Color(0xFF163A5C);
  static const Color darkBorder = Color(0xFF234E76);
  static const Color darkTextPrimary = Color(0xFFF0F9FF);
  static const Color darkTextSecondary = Color(0xFFBAE6FD);
  static const Color darkTextMuted = Color(0xFF7DD3FC);

  // --- 30% Màu chữ mực Xanh Đại Dương (Độ tương phản 13.8:1, 6.1:1, 4.6:1) ---
  static const Color textPrimary = Color(0xFF0C2D48);
  static const Color textSecondary = Color(0xFF3B6384);
  static const Color textMuted = Color(0xFF52799A);

  // --- 4 Tone màu biểu tượng hài hòa theo chủ đề Xanh Nước Biển ---
  static const Color toneBlueFg = Color(0xFF0369A1);
  static const Color toneBlueBg = Color(0xFFE0F2FE);
  static const Color toneVioletFg = Color(0xFF0284C7);
  static const Color toneVioletBg = Color(0xFFE0F2FE);
  static const Color toneOrangeFg = Color(0xFFD97706);
  static const Color toneOrangeBg = Color(0xFFFFF3E0);
  static const Color toneGreenFg = Color(0xFF0D9488);
  static const Color toneGreenBg = Color(0xFFCCFBF1);

  // --- Màu trạng thái nghiệp vụ (`.status-badge`) ---
  static const Color success = Color(0xFF0D9488);
  static const Color successBg = Color(0xFFCCFBF1);
  static const Color successLight = successBg;
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFFF4DF);
  static const Color warningLight = warningBg;
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFFF0F2);
  static const Color dangerLight = dangerBg;
  static const Color info = Color(0xFF0369A1);
  static const Color infoBg = Color(0xFFE0F2FE);
}
