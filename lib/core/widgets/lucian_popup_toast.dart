// Lucian UX/UI Prompt #435 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#435

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'lucian_toast_card.dart';

export 'lucian_toast_card.dart' show LucianToastTone;

const _kToastMaxStack = 3;
const _kToastGap = 8.0;

/// Hiển thị popup toast nổi dạng deck xếp chồng (tối đa 3 thẻ) chuẩn Lucian #435:
/// dấu kiểm tự vẽ nét, thanh thời gian mảnh chạy cạn, vuốt ngang để đóng và hỗ trợ Hoàn tác.
void showLucianPopupToast(
  BuildContext context, {
  required String message,
  LucianToastTone tone = LucianToastTone.success,
  String? actionLabel,
  VoidCallback? onAction,
  String? undoneMessage,
  Duration duration = const Duration(milliseconds: 4500),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null || !overlay.mounted) return;
  _LucianToastDeckController.instance.enqueue(
    overlay: overlay,
    item: LucianToastEntry(
      id: _LucianToastDeckController.instance.nextId(),
      message: message,
      tone: tone,
      actionLabel: actionLabel,
      onAction: onAction,
      undoneMessage: undoneMessage,
      duration: duration,
    ),
  );
}

/// Xóa sạch toàn bộ popup toast đang hiển thị (dùng khi đăng xuất hoặc tearDown trong test).
void clearLucianPopupToasts() => _LucianToastDeckController.instance.clearAll();

class _LucianToastDeckController {
  _LucianToastDeckController._();
  static final instance = _LucianToastDeckController._();

  final List<LucianToastEntry> _items = [];
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);
  OverlayState? _overlay;
  OverlayEntry? _entry;
  bool _expanded = false;
  int _seq = 0;

  int nextId() => ++_seq;

  void enqueue({required OverlayState overlay, required LucianToastEntry item}) {
    if (_overlay != overlay || _entry == null || !(_overlay?.mounted ?? false)) {
      _detachEntryOnly();
      _items.clear();
      _expanded = false;
      _overlay = overlay;
      _entry = OverlayEntry(
        builder: (_) => _LucianToastDeckView(controller: this, ownerOverlay: overlay, revision: _revision),
      );
      overlay.insert(_entry!);
    }
    _items.add(item);
    if (_items.length > _kToastMaxStack) {
      _items.removeAt(0);
    }
    _revision.value++;
  }

  void toggleExpanded([bool? value]) {
    final next = value ?? !_expanded;
    if (_expanded == next) return;
    _expanded = next;
    _revision.value++;
  }

  void markUndone(int id) {
    for (final t in _items) {
      if (t.id == id && !t.undone) {
        t.undone = true;
        t.onAction?.call();
        _revision.value++;
        break;
      }
    }
  }

  void dismiss(int id) {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx < 0) return;
    _items.removeAt(idx);
    if (_items.isEmpty) {
      _expanded = false;
      _detachEntryOnly();
    } else {
      if (_items.length == 1) _expanded = false;
      _revision.value++;
    }
  }

  void onOwnerDisposed(OverlayState owner) {
    if (_overlay != owner) return;
    _items.clear();
    _expanded = false;
    _overlay = null;
    _entry = null;
  }

  void clearAll() {
    _items.clear();
    _expanded = false;
    _detachEntryOnly();
    _revision.value++;
  }

  void _detachEntryOnly() {
    final entry = _entry;
    _entry = null;
    _overlay = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }
}

class _LucianToastDeckView extends StatefulWidget {
  const _LucianToastDeckView({required this.controller, required this.ownerOverlay, required this.revision});

  final _LucianToastDeckController controller;
  final OverlayState ownerOverlay;
  final ValueNotifier<int> revision;

  @override
  State<_LucianToastDeckView> createState() => _LucianToastDeckViewState();
}

class _LucianToastDeckViewState extends State<_LucianToastDeckView> {
  @override
  void dispose() {
    widget.controller.onOwnerDisposed(widget.ownerOverlay);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: widget.revision,
      builder: (context, _, _) {
        final items = List<LucianToastEntry>.of(widget.controller._items);
        if (items.isEmpty) return const SizedBox.shrink();
        final reducedMotion = MediaQuery.disableAnimationsOf(context);
        final open = widget.controller._expanded && items.length > 1;
        final deckHeight = open
            ? items.length * kLucianToastHeight + (items.length - 1) * _kToastGap + 8
            : kLucianToastHeight + 28;
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

        return Positioned(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.md + bottomInset,
          child: SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AnimatedContainer(
                  duration: reducedMotion ? Duration.zero : kLucianToastExitDuration,
                  curve: Curves.easeOut,
                  height: deckHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      for (final (k, item) in items.indexed)
                        AnimatedPositioned(
                          key: ValueKey(item.id),
                          duration: reducedMotion ? Duration.zero : kLucianToastEnterDuration,
                          curve: kLucianToastEnterCurve,
                          left: 0,
                          right: 0,
                          bottom: open
                              ? (items.length - 1 - k) * (kLucianToastHeight + _kToastGap)
                              : (items.length - 1 - k) * 11.0,
                          child: Semantics(
                            liveRegion: true,
                            label: item.message,
                            child: LucianToastCard(
                              item: item,
                              depthFromFront: items.length - 1 - k,
                              expanded: open,
                              canExpand: items.length > 1,
                              onToggleExpand: () => widget.controller.toggleExpanded(),
                              onUndo: () => widget.controller.markUndone(item.id),
                              onDismiss: () => widget.controller.dismiss(item.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
