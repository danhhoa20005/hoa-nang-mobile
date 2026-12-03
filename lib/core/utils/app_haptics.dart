import 'package:flutter/services.dart';

/// Phản hồi xúc giác có kiểm soát theo tùy chọn `hapticsEnabled` của người dùng.
abstract final class AppHaptics {
  static bool enabled = true;

  static void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void selection() {
    if (enabled) HapticFeedback.selectionClick();
  }
}
