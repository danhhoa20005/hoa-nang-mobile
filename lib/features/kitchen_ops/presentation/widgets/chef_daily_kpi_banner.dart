import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';

/// Khối tổng quan suất ăn ngày dùng bộ thẻ quản lý Hoa Nắng (`HnStatusHeroCard`, `HnStatStrip`)
/// kết hợp **Lucian #098** cuộn số, **Lucian #472** tiến độ chia suất và **Lucian #072** cảnh báo điểm danh/dị ứng.
class ChefDailyKpiBanner extends StatelessWidget {
  const ChefDailyKpiBanner({
    super.key,
    required this.state,
    this.onRetryAllergies,
    this.onOpenAllergyDirectory,
    this.onOpenServingsBreakdown,
  });

  final ChefDailyState state;
  final VoidCallback? onRetryAllergies;
  final VoidCallback? onOpenAllergyDirectory;
  final VoidCallback? onOpenServingsBreakdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final missingClasses = state.servingPlan?.missingAttendanceClasses ?? const <ClassroomServingPlan>[];
    final closing = state.reconciliation?.closing;

    final heroTitleColor = isDark ? const Color(0xFFFEF3C7) : const Color(0xFF714908);
    final planned = state.totalPlanned;
    final cooked = state.totalCooked;
    final delivered = state.totalDelivered;
    final received = state.totalReceived;
    final inTransit = (delivered - received).clamp(0, planned);
    final waitingDeliver = (cooked - delivered).clamp(0, planned);
    final remainingCook = (planned - cooked).clamp(0, planned);
    final headlineText = '$cooked/$planned suất';
    final allergyHeroText = state.allergyLoadFailed
        ? 'Thiếu dữ liệu dị ứng (${state.failedAllergyClassroomNames.length} lớp)'
        : '${state.totalAllergyStudents} bé dị ứng/bệnh lý';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: HnHeroTone.warm,
          eyebrow: 'SUẤT ĂN HÔM NAY',
          headline: headlineText,
          headlineWidget: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: LucianRollingMetric(
              value: headlineText,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 23,
                height: 1.18,
                fontWeight: FontWeight.w800,
                color: heroTitleColor,
                letterSpacing: -0.45,
              ),
            ),
          ),
          subtitle: 'Đã giao: $delivered · Lớp nhận: $received · $allergyHeroText',
          badge: AppStatusChip(
            label: state.isClosed ? 'Đã chốt sổ' : 'Đang vận hành',
            tone: state.isClosed ? StatusTone.success : StatusTone.warning,
            dense: true,
          ),
          mascotAsset: HoaNangKitAssets.mascotCelebrate,
        ),
        if (state.allergyLoadFailed) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.gpp_maybe_rounded,
            title: 'Chưa tải được dữ liệu dị ứng (${state.failedAllergyClassroomNames.length} lớp)',
            message:
                'Chưa tải được dữ liệu dị ứng của ${state.failedAllergyClassroomNames.length} lớp '
                '(${state.failedAllergyClassroomNames.join(', ')}) — KHÔNG suy diễn là không có dị ứng.',
            action: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (onRetryAllergies != null)
                  AppButton(
                    label: 'Thử lại',
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.danger,
                    expand: false,
                    onPressed: onRetryAllergies,
                  ),
                if (onOpenAllergyDirectory != null)
                  AppButton(
                    label: 'Sổ dị ứng',
                    icon: Icons.no_meals_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onOpenAllergyDirectory,
                  ),
              ],
            ),
          ),
        ],
        if (state.totalAllergyStudents > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.no_meals_rounded,
            title: 'Lưu ý ${state.totalAllergyStudents} bé dị ứng / chế độ ăn riêng',
            message: 'Tách khay và dán nhãn tên bé rõ ràng trước khi bàn giao suất ăn cho giáo viên lớp.',
            action: onOpenAllergyDirectory == null
                ? null
                : AppButton(
                    label: 'Tra cứu sổ dị ứng',
                    icon: Icons.search_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onOpenAllergyDirectory,
                  ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: 'Đã chốt ĐD', value: '${state.confirmedServings}', accentColor: sem.success),
            HnStatItem(label: 'Dự kiến', value: '${state.projectedServings}', accentColor: sem.warning),
            HnStatItem(label: 'Đã nấu', value: '$cooked', accentColor: sem.info),
          ],
        ),
        if (onOpenServingsBreakdown != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
              onPressed: onOpenServingsBreakdown,
              icon: const Icon(Icons.table_chart_outlined, size: 18),
              label: const Text('Bảng suất theo lớp & lịch sử'),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        LucianSegmentedMeter(
          title: 'Tiến độ nấu & chia suất',
          summaryText: '$received/$planned nhận',
          subtitle: _meterSubtitle(state),
          segments: [
            LucianMeterSegment(
              label: 'Lớp nhận',
              value: received.toDouble(),
              valueText: '$received',
              color: sem.success,
            ),
            LucianMeterSegment(
              label: 'Đang giao',
              value: inTransit.toDouble(),
              valueText: '$inTransit',
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: 'Chờ giao',
              value: waitingDeliver.toDouble(),
              valueText: '$waitingDeliver',
              color: sem.info,
            ),
            LucianMeterSegment(
              label: 'Chưa nấu',
              value: remainingCook.toDouble(),
              valueText: '$remainingCook',
              color: scheme.surfaceContainerHighest,
              isRemainder: true,
            ),
          ],
        ),
        if (closing != null) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.success,
            title: 'Đã chốt đối soát suất ăn cuối ngày',
            message:
                '${closing.closedAt != null ? 'Chốt lúc ${Formatters.dateTime(closing.closedAt)} · ' : ''}'
                'Còn lại: ${closing.leftoverCookedCount} suất · Hủy: ${closing.disposedCookedCount} suất'
                '${closing.note.isNotEmpty ? ' · ${closing.note}' : ''}',
          ),
        ],
        if (missingClasses.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title:
                '${missingClasses.length} lớp chưa hoàn tất điểm danh '
                '(${state.servingPlan?.totalUnmarkedStudents ?? 0} trẻ)',
            message: missingClasses.map((c) => '${c.className} (còn ${c.unmarkedCount})').join(' · '),
            details:
                'Số suất dự kiến sẽ tự cập nhật ngay khi giáo viên hoàn tất điểm danh. '
                'Bếp nên kiểm tra lại trước khi nấu mẻ cuối.',
            detailsLabel: 'Lưu ý chia suất',
          ),
        ],
      ],
    );
  }

  static String _meterSubtitle(ChefDailyState state) {
    if (state.allergyLoadFailed) {
      return 'Chưa tải đủ dữ liệu dị ứng (${state.failedAllergyClassroomNames.length} lớp lỗi) — KHÔNG suy diễn là không có dị ứng.';
    }
    if (state.totalAllergyStudents > 0) {
      return 'Có ${state.totalAllergyStudents} bé cần khay dị ứng/bệnh lý riêng hôm nay.';
    }
    return 'Không có cảnh báo khay dị ứng phát sinh hôm nay.';
  }
}
