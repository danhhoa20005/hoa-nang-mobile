// Lucian UX/UI Prompt #073 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#073

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/app_haptics.dart';

/// Một thông báo ngắn cuộn trong dải [LucianRollingBanner] (#073).
class LucianBannerMessage {
  const LucianBannerMessage({required this.title, required this.subtitle, this.tag = 'MỚI', this.onTap});

  final String title;
  final String subtitle;
  final String tag;
  final VoidCallback? onTap;
}

/// Dải thông báo cuộn lên liên tục chuẩn **Lucian #073**:
/// trượt dọc êm ái (`550ms ease`), hiển thị các gạch tiến trình nhỏ bên phải, hỗ trợ bấm nút
/// chuyển tin kế tiếp hoặc thu gọn gọn gàng (và tôn trọng `disableAnimations` / không chặn `pumpAndSettle`).
class LucianRollingBanner extends StatefulWidget {
  const LucianRollingBanner({
    super.key,
    required this.messages,
    this.autoRotate = false,
    this.dismissible = true,
    this.onTapAll,
  });

  final List<LucianBannerMessage> messages;
  final bool autoRotate;
  final bool dismissible;
  final VoidCallback? onTapAll;

  @override
  State<LucianRollingBanner> createState() => _LucianRollingBannerState();
}

class _LucianRollingBannerState extends State<LucianRollingBanner> {
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);

  int _index = 0;
  bool _closed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant LucianRollingBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.messages.length && widget.messages.isNotEmpty) {
      _index = 0;
    }
    if (oldWidget.autoRotate != widget.autoRotate || oldWidget.messages.length != widget.messages.length) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    if (!widget.autoRotate || widget.messages.length < 2) return;
    _timer = Timer.periodic(const Duration(milliseconds: 4000), (_) {
      if (mounted && !_closed) {
        setState(() => _index = (_index + 1) % widget.messages.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _next() {
    if (widget.messages.length < 2) return;
    AppHaptics.selection();
    setState(() => _index = (_index + 1) % widget.messages.length);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final current = widget.messages[_index.clamp(0, widget.messages.length - 1)];

    final body = _closed
        ? const SizedBox.shrink()
        : ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: current.onTap ?? widget.onTapAll,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [tactile.heroStart, tactile.heroEnd],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          current.tag,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 480),
                          switchInCurve: _ease,
                          switchOutCurve: _ease,
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Align(
                            key: ValueKey('msg-$_index-${current.title}'),
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  current.title,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (current.subtitle.isNotEmpty)
                                  Text(
                                    current.subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.86),
                                      height: 1.25,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (widget.messages.length > 1) ...[
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < widget.messages.length; i++)
                              Container(
                                width: i == _index ? 14 : 7,
                                height: 3,
                                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: i == _index ? 1.0 : 0.35),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Tin tiếp theo',
                          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                          padding: EdgeInsets.zero,
                          onPressed: _next,
                          icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20),
                        ),
                      ],
                      if (widget.dismissible)
                        IconButton(
                          tooltip: 'Đóng dải tin',
                          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            AppHaptics.selection();
                            setState(() => _closed = true);
                          },
                          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 17),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
    if (reducedMotion) return body;
    return AnimatedSize(duration: const Duration(milliseconds: 420), curve: _ease, child: body);
  }
}
