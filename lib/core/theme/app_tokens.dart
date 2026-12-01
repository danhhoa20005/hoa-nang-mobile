import 'package:flutter/widgets.dart';

/// Design tokens dùng chung. Không hard-code kích thước trong widget.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets page = EdgeInsets.fromLTRB(md, xs, md, xl);
  static const EdgeInsets card = EdgeInsets.all(md);
}

abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius input = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(100));
}

abstract final class AppSizes {
  /// Touch target tối thiểu theo Material.
  static const double minTouch = 48;
  static const double avatarSm = 36;
  static const double avatarMd = 46;
  static const double avatarLg = 56;
  static const double iconSm = 18;
  static const double icon = 22;
  static const double maxContentWidth = 640;
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 320);
}
