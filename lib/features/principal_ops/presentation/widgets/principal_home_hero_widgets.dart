import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/principal_dashboard_entities.dart';

/// Thẻ hero tổng quan đầu trang chủ Ban Giám hiệu (`PR01`).
class PrincipalHomeHeroCard extends StatelessWidget {
  const PrincipalHomeHeroCard({super.key, required this.summary, required this.isVicePrincipal, required this.onTap});

  final ExecutiveSummary summary;
  final bool isVicePrincipal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final st = summary.students;
    final boarding = summary.boarding;
    final headlineText = '${st.todayAttendanceRate}% · ${st.attendedToday}/${st.totalEnrolled} bé';
    final heroTitleColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;

    return HnStatusHeroCard(
      tone: HnHeroTone.mint,
      eyebrow: isVicePrincipal ? 'CHUYÊN CẦN & BÁN TRÚ HÔM NAY' : 'VẬN HÀNH TOÀN TRƯỜNG HÔM NAY',
      headline: headlineText,
      headlineWidget: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: LucianRollingMetric(
          value: headlineText,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 22,
            height: 1.18,
            fontWeight: FontWeight.w800,
            color: heroTitleColor,
            letterSpacing: -0.45,
          ),
        ),
      ),
      subtitle: isVicePrincipal
          ? '${st.classesCompletedAttendance}/${st.totalClassrooms} lớp điểm danh xong · ${boarding.activeMenuName}'
          : 'Chờ đón: ${st.atSchoolWaitingPickup} bé · ${st.classesCompletedAttendance}/${st.totalClassrooms} lớp điểm danh xong',
      badge: AppStatusChip(dense: true, label: '${st.totalClassrooms} lớp', tone: StatusTone.success),
      mascotAsset: isVicePrincipal ? HoaNangKitAssets.mascotReading : HoaNangKitAssets.mascotCelebrate,
      onTap: onTap,
    );
  }
}

/// Dải 3 chỉ số nổi bật ngay dưới thẻ hero trang chủ Ban Giám hiệu.
class PrincipalHomeStatStrip extends StatelessWidget {
  const PrincipalHomeStatStrip({
    super.key,
    required this.summary,
    required this.isVicePrincipal,
    required this.pendingTotal,
    required this.onOpenAttendance,
    required this.onOpenApprovals,
    required this.onOpenFinance,
    required this.onOpenKitchen,
  });

  final ExecutiveSummary summary;
  final bool isVicePrincipal;
  final int pendingTotal;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenFinance;
  final VoidCallback onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final st = summary.students;
    final fin = summary.finance;
    final boarding = summary.boarding;

    return HnStatStrip(
      items: [
        HnStatItem(
          label: 'Chuyên cần',
          value: '${st.todayAttendanceRate}%',
          accentColor: sem.success,
          onTap: onOpenAttendance,
        ),
        HnStatItem(
          label: 'Chờ duyệt',
          value: '$pendingTotal',
          accentColor: pendingTotal > 0 ? sem.warning : sem.info,
          onTap: onOpenApprovals,
        ),
        if (!isVicePrincipal && fin != null)
          HnStatItem(
            label: 'Thực thu',
            value: '${fin.collectionRate}%',
            accentColor: Theme.of(context).colorScheme.primary,
            onTap: onOpenFinance,
          )
        else
          HnStatItem(
            label: 'Suất ăn',
            value: '${boarding.cookedMealsToday}/${boarding.plannedMealsToday}',
            accentColor: sem.info,
            onTap: onOpenKitchen,
          ),
      ],
    );
  }
}

/// Khối tiện ích cá nhân của Ban Giám hiệu (chấm công, lịch phân công, thông báo nội bộ).
class PrincipalPersonalUtilitiesSection extends StatelessWidget {
  const PrincipalPersonalUtilitiesSection({super.key, required this.showTimekeeping, required this.showHr});

  final bool showTimekeeping;
  final bool showHr;

  @override
  Widget build(BuildContext context) {
    if (!showTimekeeping && !showHr) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: 'Tiện ích cá nhân', topPadding: AppSpacing.md),
        HnGroupedCard(
          children: [
            if (showTimekeeping)
              HnGroupedRow(
                title: 'Chấm công cá nhân',
                subtitle: 'Theo dõi lượt chấm công và bù công trong tháng',
                icon: Icons.fingerprint_rounded,
                showChevron: true,
                onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.principal)),
              ),
            if (showHr) ...[
              HnGroupedRow(
                title: 'Lịch phân công tuần',
                subtitle: 'Xem lịch công tác và ca trực đã phân công',
                icon: Icons.calendar_month_outlined,
                showChevron: true,
                onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.principal)),
              ),
              HnGroupedRow(
                title: 'Thông báo nội bộ',
                subtitle: 'Đọc bản tin và chỉ đạo nội bộ toàn trường',
                icon: Icons.campaign_outlined,
                showChevron: true,
                onTap: () => context.push(StaffTimekeepingPaths.internalNoticesFor(UserRole.principal)),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
