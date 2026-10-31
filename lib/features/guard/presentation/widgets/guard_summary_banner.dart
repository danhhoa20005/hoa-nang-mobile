import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_action_grid.dart';
import '../../../../shared/widgets/app_hero_card.dart';

/// Khối tổng quan nhanh ca trực cổng của Bảo vệ (`GuardSummaryBanner`)
/// thiết kế theo tông Xanh Nước Biển ([AppHeroCard]) kèm lưới Mobile Bento 2 cột ([AppActionGrid]).
class GuardSummaryBanner extends StatelessWidget {
  const GuardSummaryBanner({
    super.key,
    required this.date,
    required this.visitorsInsideCount,
    required this.openIncidentsCount,
    required this.onCreateVisitor,
    required this.onCreateIncident,
    required this.onOpenTimekeeping,
    this.onOpenStaffHr,
  });

  final String date;
  final int visitorsInsideCount;
  final int openIncidentsCount;
  final VoidCallback onCreateVisitor;
  final VoidCallback onCreateIncident;
  final VoidCallback onOpenTimekeeping;
  final VoidCallback? onOpenStaffHr;

  Widget _statBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTextStyles.metricValue.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.heroTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = <AppActionItem>[
      AppActionItem(
        Icons.warning_amber_rounded,
        'Báo cáo sự cố',
        onCreateIncident,
        'Ghi nhận an ninh cổng',
      ),
      AppActionItem(
        Icons.fingerprint_rounded,
        'Chấm công ca trực',
        onOpenTimekeeping,
        'Vào ca & điều chỉnh',
      ),
      if (onOpenStaffHr != null)
        AppActionItem(
          Icons.payments_outlined,
          'Nghỉ phép & Lương',
          onOpenStaffHr!,
          'Phiếu lương nhân sự',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppHeroCard(
          kicker: 'CA TRỰC AN NINH CỔNG TRƯỜNG',
          title: 'Trực cổng ngày ${SchoolDateUtils.formatVietnameseDate(date)}',
          primaryActionLabel: 'Ghi nhận khách vào cổng',
          primaryActionIcon: Icons.person_add_alt_1_rounded,
          onPrimaryAction: onCreateVisitor,
          children: [
            Row(
              children: [
                _statBox('$visitorsInsideCount', 'Khách trong trường'),
                const SizedBox(width: AppSpacing.sm),
                _statBox('$openIncidentsCount', 'Sự cố đang mở'),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppActionGrid(kicker: 'NGHIỆP VỤ TRỰC CỔNG & NHÂN SỰ', items: actions),
      ],
    );
  }
}
