// Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Một lựa chọn trong thanh phân đoạn trượt viên thuốc [HnSegmentedTabs].
class HnSegmentOption<T> {
  const HnSegmentOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Thanh phân đoạn có viên thuốc trượt đàn hồi theo Lucian #039:
/// nền chọn dạng pill lướt mượt sang tab mới (`440ms cubic-bezier(.34,1.25,.5,1)`),
/// hỗ trợ bàn phím mũi tên Trái/Phải, tương phản WCAG AA Light/Dark và vùng chạm ≥ 48dp.
class HnSegmentedTabs<T> extends StatelessWidget {
  const HnSegmentedTabs({super.key, required this.options, required this.selected, required this.onChanged});

  final List<HnSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T>? onChanged;

  void _step(int delta) {
    if (onChanged == null || options.isEmpty) return;
    final current = options.indexWhere((o) => o.value == selected);
    final nextIdx = ((current < 0 ? 0 : current) + delta + options.length) % options.length;
    if (options[nextIdx].value == selected) return;
    AppHaptics.selection();
    onChanged!(options[nextIdx].value);
  }

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final trackBg = theme.brightness == Brightness.dark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final selectedIndex = options.indexWhere((o) => o.value == selected).clamp(0, options.length - 1);
    final count = options.length;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * selectedIndex / (count - 1));

    return FocusableActionDetector(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _PrevTabIntent(),
        SingleActivator(LogicalKeyboardKey.arrowRight): _NextTabIntent(),
      },
      actions: <Type, Action<Intent>>{
        _PrevTabIntent: CallbackAction<_PrevTabIntent>(onInvoke: (_) => _step(-1)),
        _NextTabIntent: CallbackAction<_NextTabIntent>(onInvoke: (_) => _step(1)),
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        decoration: BoxDecoration(
          color: trackBg,
          borderRadius: AppRadius.buttonRadius,
          border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
        ),
        child: Stack(
          children: [
            // Viên thuốc trượt đàn hồi Lucian #039 theo chuẩn Duolingo viền Macaw Blue + đáy cứng
            Positioned.fill(
              child: AnimatedAlign(
                duration: reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 440),
                curve: const Cubic(0.34, 1.22, 0.5, 1.0),
                alignment: Alignment(alignX, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.button - 3),
                      border: Border.all(
                        color: theme.brightness == Brightness.dark ? AppPalette.darkActionStrong : AppPalette.macawBlue,
                        width: AppSizes.borderWidth,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final opt in options)
                  Expanded(
                    child: _SegmentItem<T>(
                      option: opt,
                      selected: opt.value == selected,
                      reducedMotion: reducedMotion,
                      onTap: onChanged == null
                          ? null
                          : () {
                              if (opt.value == selected) return;
                              AppHaptics.selection();
                              onChanged!(opt.value);
                            },
                      selectedFg: scheme.onSecondaryContainer,
                      idleFg: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrevTabIntent extends Intent {
  const _PrevTabIntent();
}

class _NextTabIntent extends Intent {
  const _NextTabIntent();
}

class _SegmentItem<T> extends StatelessWidget {
  const _SegmentItem({
    required this.option,
    required this.selected,
    required this.reducedMotion,
    required this.onTap,
    required this.selectedFg,
    required this.idleFg,
  });

  final HnSegmentOption<T> option;
  final bool selected;
  final bool reducedMotion;
  final VoidCallback? onTap;
  final Color selectedFg;
  final Color idleFg;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? selectedFg : idleFg;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.chip,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2, vertical: AppSpacing.xs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (option.icon != null) ...[Icon(option.icon, size: 18, color: fg), const SizedBox(width: 6)],
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 240),
                    style:
                        Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: fg,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        ) ??
                        TextStyle(color: fg),
                    child: AppReadableText(
                      option.label,
                      textAlign: TextAlign.center,
                      preferSingleLine: true,
                      minSingleLineScale: 0.76,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
