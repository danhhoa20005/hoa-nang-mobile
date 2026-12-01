import 'package:flutter/widgets.dart';

/// Design tokens dùng chung theo chuẩn Sunny Garden (`design-system/tokens.json`).
/// Không hard-code kích thước trong widget nghiệp vụ.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  static const EdgeInsets page = EdgeInsets.fromLTRB(md, xs, md, xl);
  static const EdgeInsets card = EdgeInsets.all(md);

  /// Lề ngang thích ứng theo bề rộng màn hình (Manifesto §6.1: 16 / 20 / 24dp).
  static double screenGutter(double width) {
    if (width < AppBreakpoints.compactMax) return md;
    if (width < AppBreakpoints.mediumMin) return lg;
    return xl;
  }
}

/// Breakpoints responsive theo cửa sổ hiển thị (Manifesto §6.2 — không theo tên thiết bị).
abstract final class AppBreakpoints {
  static const double compactMax = 360;
  static const double mediumMin = 600;
  static const double expandedMin = 840;
}

abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double sheet = 28;

  static const BorderRadius row = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius hero = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(999));
}

abstract final class AppSizes {
  /// Vùng chạm tối thiểu cross-platform 48×48 logical px (Manifesto §6.1).
  static const double minTouch = 48;
  static const double buttonMinHeight = 52;
  static const double inputMinHeight = 52;
  static const double avatarSm = 40;
  static const double avatarMd = 48;
  static const double avatarLg = 64;
  static const double iconSm = 18;
  static const double icon = 22;
  static const double maxFormWidth = 560;
  static const double maxContentWidth = 640;
}

/// Token chuyển động chuẩn Sunny Garden (Manifesto §12).
abstract final class AppDurations {
  static const Duration press = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 240);
  static const Duration sheet = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 320);
}
