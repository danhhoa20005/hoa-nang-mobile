import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Thời gian tự động ẩn lại thông tin nhạy cảm sau khi người dùng mở xem (HN-R11).
const Duration kPrivacyAutoHideDuration = Duration(seconds: 60);

/// Nút bật/tắt hiển thị dữ liệu nhạy cảm dùng chung (Phiếu lương, Hồ sơ cá nhân, Tài khoản).
///
/// SECURITY (HN-R11): Khi [revealed] = true và có [onAutoHide], tự động ẩn lại
/// ngay khi ứng dụng rời foreground (`inactive`/`hidden`/`paused`) hoặc quá thời
/// gian [autoHideAfter] để tránh lộ SĐT/CCCD/STK/lương khi để máy không giám sát.
class PrivacyRevealButton extends StatefulWidget {
  const PrivacyRevealButton({
    super.key,
    required this.revealed,
    required this.onToggle,
    required this.showLabel,
    required this.hideLabel,
    this.onAutoHide,
    this.autoHideAfter = kPrivacyAutoHideDuration,
    this.compact = false,
  });

  final bool revealed;
  final VoidCallback onToggle;
  final VoidCallback? onAutoHide;
  final Duration autoHideAfter;
  final String showLabel;
  final String hideLabel;
  final bool compact;

  @override
  State<PrivacyRevealButton> createState() => _PrivacyRevealButtonState();
}

class _PrivacyRevealButtonState extends State<PrivacyRevealButton> {
  Timer? _autoHideTimer;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChanged);
    _syncAutoHideTimer();
  }

  @override
  void didUpdateWidget(covariant PrivacyRevealButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revealed != widget.revealed || oldWidget.autoHideAfter != widget.autoHideAfter) {
      _syncAutoHideTimer();
    }
  }

  void _onLifecycleChanged(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && widget.revealed) {
      _triggerAutoHide();
    }
  }

  void _syncAutoHideTimer() {
    _autoHideTimer?.cancel();
    _autoHideTimer = null;
    if (widget.revealed && widget.onAutoHide != null && widget.autoHideAfter > Duration.zero) {
      _autoHideTimer = Timer(widget.autoHideAfter, _triggerAutoHide);
    }
  }

  void _triggerAutoHide() {
    _autoHideTimer?.cancel();
    _autoHideTimer = null;
    if (!mounted || !widget.revealed) return;
    widget.onAutoHide?.call();
  }

  @override
  void dispose() {
    _autoHideTimer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.revealed ? widget.hideLabel : widget.showLabel;
    final icon = widget.revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined;
    if (widget.compact) {
      return IconButton(
        tooltip: label,
        onPressed: () {
          AppHaptics.selection();
          widget.onToggle();
        },
        icon: Icon(icon, size: AppSizes.icon),
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
      ),
      onPressed: () {
        AppHaptics.selection();
        widget.onToggle();
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSm),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: Text(label, maxLines: 2, softWrap: true)),
        ],
      ),
    );
  }
}
