// Lucian UX/UI Prompt #044 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#044

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Một mục có thể mở rộng trong [LucianAccordion] (#044).
class LucianAccordionItem {
  const LucianAccordionItem({
    required this.title,
    required this.body,
    this.indexLabel,
    this.subtitle,
    this.trailingBadge,
  });

  final String title;
  final Widget body;
  final String? indexLabel;
  final String? subtitle;
  final Widget? trailingBadge;
}

/// Khối accordion mở 1 mục mỗi lần chuẩn **Lucian #044**:
/// khi mở, thẻ nhấc nhẹ (`-2dp`, `500ms spring`), dấu `+` xoay mượt thành `−` (`90° → 180°`),
/// nội dung mở rộng êm ái (`500ms ease`) và tự thu gọn các mục khác.
class LucianAccordion extends StatefulWidget {
  const LucianAccordion({super.key, required this.items, this.initialOpenIndex = 0});

  final List<LucianAccordionItem> items;
  final int? initialOpenIndex;

  @override
  State<LucianAccordion> createState() => _LucianAccordionState();
}

class _LucianAccordionState extends State<LucianAccordion> {
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  int? _openIndex;

  @override
  void initState() {
    super.initState();
    _openIndex = widget.initialOpenIndex;
  }

  void _toggle(int index) {
    AppHaptics.selection();
    setState(() => _openIndex = _openIndex == index ? null : index);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.items.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          _AccordionTile(
            item: widget.items[i],
            indexLabel: widget.items[i].indexLabel ?? (i + 1).toString().padLeft(2, '0'),
            isOpen: _openIndex == i,
            reducedMotion: reducedMotion,
            ease: _ease,
            spring: _spring,
            onTap: () => _toggle(i),
          ),
        ],
      ],
    );
  }
}

class _AccordionTile extends StatelessWidget {
  const _AccordionTile({
    required this.item,
    required this.indexLabel,
    required this.isOpen,
    required this.reducedMotion,
    required this.ease,
    required this.spring,
    required this.onTap,
  });

  final LucianAccordionItem item;
  final String indexLabel;
  final bool isOpen;
  final bool reducedMotion;
  final Curve ease;
  final Curve spring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final duration = reducedMotion ? Duration.zero : AppDurations.springSlow;

    return AnimatedContainer(
      duration: duration,
      curve: spring,
      transform: Matrix4.translationValues(0, isOpen ? -2 : 0, 0),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOpen ? tactile.outlineInteractive : tactile.outlineSubtle,
          width: AppSizes.borderWidth,
        ),
        boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: Offset(0, isOpen ? 3 : 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              expanded: isOpen,
              label: item.title,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      child: Row(
                        children: [
                          Text(
                            indexLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isOpen ? scheme.primary : scheme.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppReadableText(
                                  item.title,
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  preferSingleLine: true,
                                ),
                                if (item.subtitle != null && item.subtitle!.isNotEmpty)
                                  AppReadableText(
                                    item.subtitle!,
                                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                    preferSingleLine: false,
                                  ),
                              ],
                            ),
                          ),
                          if (item.trailingBadge != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            item.trailingBadge!,
                          ],
                          const SizedBox(width: AppSpacing.xs),
                          _PlusMinusButton(isOpen: isOpen, reducedMotion: reducedMotion, spring: spring),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (reducedMotion)
              isOpen
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.xxxl, 0, AppSpacing.md, AppSpacing.md),
                      child: item.body,
                    )
                  : const SizedBox(width: double.infinity)
            else
              AnimatedCrossFade(
                duration: AppDurations.spring,
                sizeCurve: ease,
                firstCurve: ease,
                secondCurve: ease,
                crossFadeState: isOpen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xxxl, 0, AppSpacing.md, AppSpacing.md),
                  child: item.body,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlusMinusButton extends StatelessWidget {
  const _PlusMinusButton({required this.isOpen, required this.reducedMotion, required this.spring});

  final bool isOpen;
  final bool reducedMotion;
  final Curve spring;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dur = reducedMotion ? Duration.zero : AppDurations.springSlow;
    final barColor = isOpen ? scheme.onPrimary : scheme.onSurface;

    return AnimatedContainer(
      duration: dur,
      curve: spring,
      width: 30,
      height: 30,
      decoration: BoxDecoration(shape: BoxShape.circle, color: isOpen ? scheme.primary : scheme.surfaceContainerHigh),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 11,
            height: 2,
            decoration: BoxDecoration(color: barColor, borderRadius: BorderRadius.circular(2)),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: isOpen ? math.pi : math.pi / 2),
            duration: dur,
            curve: spring,
            builder: (_, angle, child) => Transform.rotate(angle: angle, child: child),
            child: Container(
              width: 11,
              height: 2,
              decoration: BoxDecoration(color: barColor, borderRadius: BorderRadius.circular(2)),
            ),
          ),
        ],
      ),
    );
  }
}
