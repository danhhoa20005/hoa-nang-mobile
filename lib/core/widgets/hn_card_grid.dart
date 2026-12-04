import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Lưới thẻ đồng đều chiều cao chuẩn **Facebook Card Architecture**:
///
/// Khác với `Wrap` (khiến hai thẻ cạnh nhau bị lệch đáy khi một thẻ xuống 2 dòng chữ),
/// [HnCardGrid] nhóm các phần tử theo từng hàng và bọc bằng `IntrinsicHeight` +
/// `Row(crossAxisAlignment: CrossAxisAlignment.stretch)` để mọi thẻ trong cùng một hàng
/// luôn bằng phẳng tuyệt đối ở cạnh trên & cạnh dưới.
///
/// - Tự động thu gọn xuống [compactColumns] ở màn hình hẹp (`< compactWidth`) hoặc
///   cỡ chữ lớn (`>= compactTextScale`) để bảo toàn reflow sạch ở mốc `320dp + 200%`.
/// - Khi [expandLastOrphan] = true và hàng cuối chỉ còn 1 thẻ lẻ (ví dụ 3 thẻ KPI trong
///   lưới 2 cột), thẻ lẻ tự mở rộng trọn bề ngang kiểu Bento/Insights thay vì để khoảng trống.
class HnCardGrid extends StatelessWidget {
  const HnCardGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.compactColumns = 1,
    this.compactWidth = 310,
    this.compactTextScale = 1.55,
    this.spacing = 10,
    this.runSpacing = 10,
    this.expandLastOrphan = false,
  });

  final List<Widget> children;
  final int columns;
  final int compactColumns;
  final double compactWidth;
  final double compactTextScale;
  final double spacing;
  final double runSpacing;
  final bool expandLastOrphan;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useCompact = constraints.maxWidth < compactWidth || textScale >= compactTextScale;
        final resolvedCols = (useCompact ? compactColumns : columns).clamp(1, 4);

        if (resolvedCols == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: runSpacing), children[i]],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += resolvedCols) {
          final end = (i + resolvedCols).clamp(0, children.length);
          final slice = children.sublist(i, end);
          final isSingleOrphan = expandLastOrphan && slice.length == 1 && i > 0;

          if (isSingleOrphan) {
            rows.add(slice.first);
            continue;
          }

          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < resolvedCols; col++) ...[
                    if (col > 0) SizedBox(width: spacing),
                    Expanded(child: col < slice.length ? slice[col] : const SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[if (r > 0) SizedBox(height: runSpacing), rows[r]],
          ],
        );
      },
    );
  }
}

/// Một hành động trong thanh chân thẻ kiểu Facebook Feed ([HnCardActionBar]).
class HnCardActionItem {
  const HnCardActionItem({required this.label, required this.icon, required this.onTap, this.color});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
}

/// Thanh hành động chân thẻ kiểu Facebook (đường kẻ mảnh + các nút vùng chạm >= 48dp dàn đều).
class HnCardActionBar extends StatelessWidget {
  const HnCardActionBar({super.key, required this.actions, this.topPadding = AppSpacing.xs});

  final List<HnCardActionItem> actions;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final divider = context.tactile.outlineSubtle.withValues(alpha: 0.75);

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(height: 1, thickness: 1, color: divider),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: [
              for (final action in actions)
                Expanded(
                  child: Semantics(
                    button: true,
                    enabled: action.onTap != null,
                    label: action.label,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: action.onTap == null
                            ? null
                            : () {
                                AppHaptics.selection();
                                action.onTap!();
                              },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  action.icon,
                                  size: 18,
                                  color: action.onTap == null
                                      ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
                                      : (action.color ?? scheme.onSurfaceVariant),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: AppReadableText(
                                    action.label,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: action.onTap == null
                                          ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
                                          : (action.color ?? scheme.onSurfaceVariant),
                                    ),
                                    preferSingleLine: true,
                                    minSingleLineScale: 0.76,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
