import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';

/// Dữ liệu hiển thị cho một ô chỉ số KPI trên bảng điều khiển Ban Giám hiệu.
class PrincipalKpiData {
  const PrincipalKpiData({
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.tone = StatusTone.primary,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final StatusTone tone;
  final VoidCallback? onTap;
}

/// Lưới thẻ KPI đồng đều chiều cao chuẩn Facebook Insights (2 cột, tự mở rộng thẻ lẻ cuối kiểu 2+1 Bento,
/// thu gọn 1 cột ở màn hẹp/chữ 200%) kết hợp cuộn số **Lucian #098** ([LucianRollingMetric]).
class PrincipalKpiGrid extends StatelessWidget {
  const PrincipalKpiGrid({super.key, required this.items});

  final List<PrincipalKpiData> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return HnCardGrid(
      columns: 2,
      compactColumns: 1,
      compactWidth: 310,
      compactTextScale: 1.5,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      expandLastOrphan: true,
      children: [for (final item in items) _KpiTile(item: item)],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.item});

  final PrincipalKpiData item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = AppStatusChip.toneColors(context, item.tone);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      onTap: item.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)),
                child: Icon(item.icon, size: 19, color: fg),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppReadableText(
                  item.label,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  preferSingleLine: true,
                  minSingleLineScale: 0.76,
                ),
              ),
              if (item.onTap != null)
                Icon(Icons.chevron_right_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: LucianRollingMetric(
              value: item.value,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            AppReadableText(
              item.subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              preferSingleLine: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Thanh chọn tháng báo cáo / kỳ phê duyệt (`YYYY-MM`) theo chuẩn thẻ ngữ cảnh Hoa Nắng.
class PrincipalMonthSelector extends StatelessWidget {
  const PrincipalMonthSelector({super.key, required this.month, required this.onChanged});

  final String month;
  final ValueChanged<String> onChanged;

  String _shiftMonth(int delta) {
    final parts = month.split('-');
    final now = SchoolTime.now();
    final year = int.tryParse(parts.first) ?? now.year;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? now.month) : now.month;
    final shifted = DateTime.utc(year, m + delta, 1);
    return '${shifted.year}-${shifted.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.xxs),
      child: Row(
        children: [
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: l10n.prinPrevMonthTooltip,
            onPressed: () => onChanged(_shiftMonth(-1)),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(9)),
                  child: Icon(Icons.calendar_month_rounded, size: 17, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: AppReadableText(
                    l10n.prinMonthPeriodLabel(Formatters.period(month)),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    preferSingleLine: true,
                    minSingleLineScale: 0.76,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: l10n.prinNextMonthTooltip,
            onPressed: () => onChanged(_shiftMonth(1)),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// Dòng thông tin khóa-giá trị gọn cho thẻ báo cáo và phê duyệt.
class PrincipalKeyValueRow extends StatelessWidget {
  const PrincipalKeyValueRow({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ trống nhỏ gọn dùng cho từng hàng đợi thành phần.
class PrincipalEmptyQueueCard extends StatelessWidget {
  const PrincipalEmptyQueueCard({super.key, required this.message, this.icon = Icons.check_circle_outline_rounded});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
      child: Row(
        children: [
          Icon(icon, color: context.semantic.success, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
