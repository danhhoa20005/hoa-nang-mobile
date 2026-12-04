// Lucian UX/UI Prompt #408 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#408

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Một mục hành động trong popup menu tài khoản Lucian #408.
class LucianAccountMenuItem {
  const LucianAccountMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
    this.dividerBefore = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;
  final bool dividerBefore;
}

/// Hiển thị popup menu nổi bung đàn hồi theo Lucian #408:
/// bung mượt từ góc trên phải (`scale 0.16 → 1.0`, `420ms` spring) kèm mũi tên kim cương
/// và từng mục trượt hiện nối tiếp (`70ms + i * 35ms`).
Future<void> showLucianAccountMenu(
  BuildContext context, {
  required String name,
  required String subtitle,
  required List<LucianAccountMenuItem> items,
}) {
  AppHaptics.selection();
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.18),
    transitionDuration: reducedMotion ? Duration.zero : const Duration(milliseconds: 360),
    pageBuilder: (dialogCtx, _, _) =>
        _LucianAccountMenuSurface(name: name, subtitle: subtitle, items: items, reducedMotion: reducedMotion),
    transitionBuilder: (dialogCtx, anim, _, child) {
      if (reducedMotion) return child;
      final scale = Tween<double>(
        begin: 0.72,
        end: 1.0,
      ).animate(CurvedAnimation(parent: anim, curve: const Cubic(0.34, 1.32, 0.5, 1.0)));
      final fade = CurvedAnimation(
        parent: anim,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(scale: scale, alignment: Alignment.topRight, child: child),
      );
    },
  );
}

class _LucianAccountMenuSurface extends StatelessWidget {
  const _LucianAccountMenuSurface({
    required this.name,
    required this.subtitle,
    required this.items,
    required this.reducedMotion,
  });

  final String name;
  final String subtitle;
  final List<LucianAccountMenuItem> items;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final semantic = context.semantic;
    final topPad = MediaQuery.paddingOf(context).top + AppSizes.headerMinHeight + 6;

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(top: topPad, right: AppSpacing.md),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 232, maxWidth: 276),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: 18,
                    top: -5,
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          borderRadius: BorderRadius.circular(2),
                          border: Border(
                            top: BorderSide(color: tactile.outlineSubtle, width: 1.1),
                            left: BorderSide(color: tactile.outlineSubtle, width: 1.1),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: tactile.outlineSubtle, width: 1.15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.45 : 0.16),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                          spreadRadius: -8,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.sm,
                            AppSpacing.xs,
                            AppSpacing.sm,
                            AppSpacing.xs,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppReadableText(
                                name,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                preferSingleLine: true,
                              ),
                              if (subtitle.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                AppReadableText(
                                  subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                  preferSingleLine: false,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Divider(height: 1, color: tactile.outlineSubtle),
                        const SizedBox(height: AppSpacing.xxs),
                        for (final item in items) ...[
                          if (item.dividerBefore) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs, horizontal: AppSpacing.xs),
                              child: Divider(height: 1, color: tactile.outlineSubtle),
                            ),
                          ],
                          Semantics(
                            button: true,
                            label: item.label,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                Navigator.of(context).pop();
                                item.onTap();
                              },
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                                child: ExcludeSemantics(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.sm,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          item.icon,
                                          size: 19,
                                          color: item.destructive ? semantic.danger : scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: AppReadableText(
                                            item.label,
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: item.destructive ? semantic.danger : scheme.onSurface,
                                            ),
                                            preferSingleLine: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
