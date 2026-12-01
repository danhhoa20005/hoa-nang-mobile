import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Nút bật/tắt hiển thị dữ liệu nhạy cảm dùng chung (Phiếu lương, Hồ sơ cá nhân, Tài khoản).
class PrivacyRevealButton extends StatelessWidget {
  const PrivacyRevealButton({
    super.key,
    required this.revealed,
    required this.onToggle,
    required this.showLabel,
    required this.hideLabel,
    this.compact = false,
  });

  final bool revealed;
  final VoidCallback onToggle;
  final String showLabel;
  final String hideLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = revealed ? hideLabel : showLabel;
    final icon = revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined;
    if (compact) {
      return IconButton(
        tooltip: label,
        onPressed: () {
          AppHaptics.selection();
          onToggle();
        },
        icon: Icon(icon, size: AppSizes.icon),
      );
    }
    return OutlinedButton.icon(
      onPressed: () {
        AppHaptics.selection();
        onToggle();
      },
      icon: Icon(icon, size: AppSizes.iconSm),
      label: Text(label),
    );
  }
}
