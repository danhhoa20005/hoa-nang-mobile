import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';

export 'hr_status_display.dart';

/// Đọc ID tài khoản đang đăng nhập một cách an toàn (trả `null` trong widget test độc lập).
String? readCurrentUserId(BuildContext context) {
  try {
    return context.select<AuthBloc, String?>((b) => b.state.session?.user.id);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Hiển thị popup toast chuẩn Lucian khi BLoC phát thông điệp thành công hoặc lỗi thao tác.
void showHrFeedbackToast(BuildContext context, {String? message, Failure? failure}) {
  if (failure != null) {
    showLucianPopupToast(context, message: failureMessage(context.l10n, failure), tone: LucianToastTone.error);
  } else if (message != null && message.isNotEmpty) {
    showLucianPopupToast(context, message: message, tone: LucianToastTone.success);
  }
}

/// Dữ liệu 1 ô KPI ngắn gọn dùng trên các màn hình HR.
class HrKpiItem {
  const HrKpiItem({required this.label, required this.value, required this.icon, this.tone = StatusTone.primary});

  final String label;
  final String value;
  final IconData icon;
  final StatusTone tone;
}

/// Lưới KPI đồng đều chiều cao chuẩn Facebook trên [HnCardGrid] (tự gập 1 cột ở 320dp/200%).
class HrKpiGrid extends StatelessWidget {
  const HrKpiGrid({super.key, required this.items});

  final List<HrKpiItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    return HnCardGrid(
      columns: isWide ? items.length.clamp(2, 4) : 2,
      compactColumns: 1,
      compactWidth: 290,
      compactTextScale: 1.65,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      expandLastOrphan: true,
      children: [for (final item in items) _HrKpiTile(item: item)],
    );
  }
}

class _HrKpiTile extends StatelessWidget {
  const _HrKpiTile({required this.item});

  final HrKpiItem item;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppStatusChip.toneColors(context, item.tone);
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
            child: Icon(item.icon, size: 20, color: fg),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppReadableText(
                  item.value,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  singleLineOnly: true,
                ),
                AppReadableText(
                  item.label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  preferSingleLine: true,
                  minSingleLineScale: 0.88,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bộ chọn kỳ tháng/năm cho bảng lương & bảng công HR.
class HrMonthSelector extends StatelessWidget {
  const HrMonthSelector({super.key, required this.month, required this.onChanged});

  final HrPayrollMonth month;
  final ValueChanged<HrPayrollMonth> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.hrOpsPrevMonth,
            onPressed: () => onChanged(month.previous()),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Text(
              month.displayLabel,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            tooltip: l10n.hrOpsNextMonth,
            onPressed: () => onChanged(month.next()),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// Dòng thông tin gọn kèm biểu tượng dùng chung trong các thẻ nghiệp vụ HR.
class HrInfoLine extends StatelessWidget {
  const HrInfoLine({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final labelText = Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
    final valueText = Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 260 || textScale >= 1.45) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [labelText, valueText],
                  ),
                ),
              ],
            );
          }
          final labelWidth = (constraints.maxWidth * 0.36).clamp(88.0, 116.0);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              SizedBox(width: labelWidth, child: labelText),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: valueText),
            ],
          );
        },
      ),
    );
  }
}
