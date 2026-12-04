// Lucian UX/UI Prompt #455 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#455

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Trạng thái xử lý thực tế (lấy từ server, không optimistic) cho [LucianApprovalCard] (#455).
enum LucianApprovalPhase { pending, processing, approved, rejected }

/// Thẻ phê duyệt điều hành chuẩn **Lucian #455**:
/// hiển thị tiêu đề, mô tả nghiệp vụ, hộp thông số nổi bật và nút Từ chối / Phê duyệt;
/// khi đang xử lý hoặc đã xong từ server sẽ tự thu gọn mượt (`520ms spring`) thành dải trạng thái gọn.
class LucianApprovalCard extends StatelessWidget {
  const LucianApprovalCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.highlightText,
    this.icon = Icons.verified_user_outlined,
    this.phase = LucianApprovalPhase.pending,
    this.approveLabel,
    this.rejectLabel,
    this.statusLabel,
    this.onApprove,
    this.onReject,
    this.metaChip,
    this.footerNote,
  });

  final String title;
  final String subtitle;
  final String highlightText;
  final IconData icon;
  final LucianApprovalPhase phase;
  final String? approveLabel;
  final String? rejectLabel;
  final String? statusLabel;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final Widget? metaChip;
  final String? footerNote;

  static const Curve _spring = Cubic(0.30, 1.22, 0.5, 1.0);
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isCollapsed = phase != LucianApprovalPhase.pending;

    final content = isCollapsed ? _CollapsedPill(this) : _ExpandedCard(this);
    return AnimatedContainer(
      duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 480),
      curve: _spring,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(isCollapsed ? 22 : 18),
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: const Offset(0, 3))],
      ),
      child: reducedMotion
          ? content
          : AnimatedSize(duration: const Duration(milliseconds: 460), curve: _ease, child: content),
    );
  }
}

class _ExpandedCard extends StatelessWidget {
  const _ExpandedCard(this.card);

  final LucianApprovalCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(11)),
                child: Icon(card.icon, size: 19, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppReadableText(
                      card.title,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      preferSingleLine: true,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    AppReadableText(
                      card.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      preferSingleLine: false,
                    ),
                  ],
                ),
              ),
              if (card.metaChip != null) ...[const SizedBox(width: AppSpacing.xs), card.metaChip!],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: tactile.outlineSubtle),
            ),
            child: Text(
              card.highlightText,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (card.footerNote != null && card.footerNote!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(card.footerNote!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
          if (card.onApprove != null || card.onReject != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (card.onReject != null)
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                      ),
                      onPressed: () {
                        AppHaptics.selection();
                        card.onReject!();
                      },
                      child: Text(
                        card.rejectLabel ??
                            Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonReject ??
                            PureL10n.pCoreReject(),
                      ),
                    ),
                  ),
                if (card.onReject != null && card.onApprove != null) const SizedBox(width: AppSpacing.xs),
                if (card.onApprove != null)
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                      ),
                      onPressed: () {
                        AppHaptics.light();
                        card.onApprove!();
                      },
                      child: Text(
                        card.approveLabel ??
                            Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonApprove ??
                            PureL10n.pCoreApprove(),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CollapsedPill extends StatelessWidget {
  const _CollapsedPill(this.card);

  final LucianApprovalCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final scheme = theme.colorScheme;
    final sem = context.semantic;

    final (Widget leading, String label, bool struck) = switch (card.phase) {
      LucianApprovalPhase.processing => (
        SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2.2, valueColor: AlwaysStoppedAnimation(scheme.primary)),
        ),
        card.statusLabel ?? l10n?.commonProcessing ?? PureL10n.pCoreProcessing(),
        false,
      ),
      LucianApprovalPhase.approved => (
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: sem.success, shape: BoxShape.circle),
          child: Icon(
            Icons.check_rounded,
            size: 14,
            color: ThemeData.estimateBrightnessForColor(sem.success) == Brightness.light
                ? AppPalette.darkBackground
                : Colors.white,
          ),
        ),
        card.statusLabel ?? l10n?.commonApproved ?? PureL10n.pCoreApproved(),
        false,
      ),
      LucianApprovalPhase.rejected => (
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: scheme.surfaceContainerHighest, shape: BoxShape.circle),
          child: Icon(Icons.close_rounded, size: 14, color: scheme.onSurfaceVariant),
        ),
        card.statusLabel ?? l10n?.commonRejected ?? PureL10n.pCoreRejected(),
        true,
      ),
      LucianApprovalPhase.pending => (const SizedBox.shrink(), '', false),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          leading,
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppReadableText(
              card.title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: struck ? scheme.onSurfaceVariant : scheme.onSurface,
                decoration: struck ? TextDecoration.lineThrough : TextDecoration.none,
              ),
              preferSingleLine: true,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: card.phase == LucianApprovalPhase.approved ? sem.success : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
