import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/hr_directory_state.dart';

/// Khối thẻ hero tông mint (`HnStatusHeroCard`) + dải 3 chỉ số (`HnStatStrip` · **Lucian #098**) cho Tab 1 HR.
class HrHomeHeroStrip extends StatelessWidget {
  const HrHomeHeroStrip({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final total = state.employees.length;
    final active = state.activeCount;
    final activePct = total == 0 ? 0 : ((active / total) * 100).round();
    final heroTitleColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;
    final headlineText = '$active/$total đang làm';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: HnHeroTone.mint,
          eyebrow: 'TỔNG QUAN NHÂN SỰ',
          headline: headlineText,
          headlineWidget: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: LucianRollingMetric(
              value: headlineText,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 22,
                height: 1.18,
                fontWeight: FontWeight.w800,
                color: heroTitleColor,
                letterSpacing: -0.45,
              ),
            ),
          ),
          subtitle:
              'Tỷ lệ hiện diện hồ sơ $activePct% · ${state.departments.length} tổ/bộ phận · '
              '${state.accounts.length} tài khoản nội bộ',
          badge: AppStatusChip(label: '$activePct%', tone: StatusTone.success, dense: true),
          mascotAsset: HoaNangKitAssets.mascotWave,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: 'Đang làm', value: '$active', accentColor: sem.success),
            HnStatItem(label: 'Tạm nghỉ', value: '${state.onLeaveCount}', accentColor: sem.warning),
            HnStatItem(label: 'Đã nghỉ', value: '${state.resignedCount}', accentColor: theme.colorScheme.onSurface),
          ],
        ),
      ],
    );
  }
}

/// Khối biểu đồ cơ cấu nhân sự (**Lucian #472** + **Lucian #095**), lưới tác vụ 3 cột & lối tắt HR.
class HrHomeAnalyticsSection extends StatelessWidget {
  const HrHomeAnalyticsSection({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final total = state.employees.length;

    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    final roleBars = _buildRoleBars(state);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: 'Cơ cấu trạng thái nhân sự',
          summaryText: '${state.activeCount}/$total hoạt động',
          segments: [
            LucianMeterSegment(
              label: 'Đang làm',
              value: state.activeCount.toDouble(),
              valueText: '${state.activeCount}',
              color: sem.success,
            ),
            LucianMeterSegment(
              label: 'Tạm nghỉ',
              value: state.onLeaveCount.toDouble(),
              valueText: '${state.onLeaveCount}',
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: 'Đã nghỉ',
              value: state.resignedCount.toDouble(),
              valueText: '${state.resignedCount}',
              color: scheme.surfaceContainerHighest,
              isRemainder: true,
            ),
          ],
        ),
        if (roleBars.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: 'Phân bổ nhân sự theo khối',
            summaryValueText: '$total nhân sự',
            summaryDeltaText: '${state.activeCount} hoạt động',
            bars: roleBars,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          icon: Icons.verified_user_outlined,
          title: 'Bảo vệ dữ liệu & phân cấp HR',
          message:
              'SĐT và Email mặc định được che bằng PrivacyMask; CCCD, STK và lương chỉ hiển thị trong biểu mẫu hồ sơ. '
              'Hồ sơ Hiệu trưởng và Admin được khóa chỉnh sửa theo phân quyền.',
        ),
        const AppSectionHeader(title: 'Tác vụ nhân sự nhanh', topPadding: AppSpacing.md),
        Builder(
          builder: (context) {
            final tiles = <HnQuickTileItem>[
              if (isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.classrooms]))
                HnQuickTileItem(
                  label: 'Phân công',
                  icon: Icons.school_rounded,
                  imageAsset: HoaNangKitAssets.moduleSchool,
                  tintContainer: sBg,
                  tintForeground: sFg,
                  onTap: () => context.go(AppPaths.hrStaffing),
                ),
              if (isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.timekeeping]))
                HnQuickTileItem(
                  label: 'Chấm công trường',
                  icon: Icons.access_time_filled_rounded,
                  imageAsset: HoaNangKitAssets.moduleAttendance,
                  tintContainer: iBg,
                  tintForeground: iFg,
                  onTap: () => context.go(AppPaths.hrAttendance),
                ),
              if (isTenantModuleEnabled(context, TenantModules.hr))
                HnQuickTileItem(
                  label: 'Lương & Tin',
                  icon: Icons.payments_rounded,
                  imageAsset: HoaNangKitAssets.moduleFees,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  onTap: () => context.go(AppPaths.hrPayroll),
                ),
              if (isTenantModuleEnabled(context, TenantModules.timekeeping))
                HnQuickTileItem(
                  label: 'Chấm công tôi',
                  icon: Icons.fingerprint_rounded,
                  imageAsset: HoaNangKitAssets.moduleGrowth,
                  tintContainer: pBg,
                  tintForeground: pFg,
                  onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.hr))
                HnQuickTileItem(
                  label: 'Lịch làm việc',
                  icon: Icons.calendar_month_rounded,
                  imageAsset: HoaNangKitAssets.moduleCalendar,
                  tintContainer: iBg,
                  tintForeground: iFg,
                  onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                HnQuickTileItem(
                  label: 'Thông báo',
                  icon: Icons.notifications_rounded,
                  imageAsset: HoaNangKitAssets.moduleNotifications,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  onTap: () => context.push(NotificationsPaths.forRole(UserRole.hr)),
                ),
            ];
            if (tiles.isEmpty) return const SizedBox.shrink();
            return HnQuickTileGrid(items: tiles);
          },
        ),
        if (isAnyTenantModuleEnabled(context, const [TenantModules.reports, TenantModules.notifications])) ...[
          const AppSectionHeader(title: 'Lối tắt nhanh'),
          HnGroupedCard(
            children: [
              if (isTenantModuleEnabled(context, TenantModules.reports))
                HnGroupedRow(
                  title: 'Nhiệm vụ Ban Giám hiệu',
                  subtitle: 'Theo dõi và cập nhật tiến độ đầu việc được giao cho phòng Nhân sự',
                  icon: Icons.assignment_turned_in_outlined,
                  tintContainer: pBg,
                  tintForeground: pFg,
                  showChevron: true,
                  onTap: () => context.push(StaffTasksPaths.forRole(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                HnGroupedRow(
                  title: 'Thông báo nhân sự & hệ thống',
                  subtitle: 'Xem thông báo chấm công, hồ sơ và nhắc việc nội bộ',
                  icon: Icons.notifications_active_outlined,
                  tintContainer: iBg,
                  tintForeground: iFg,
                  showChevron: true,
                  onTap: () => context.push(NotificationsPaths.forRole(UserRole.hr)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static List<LucianBarDatum> _buildRoleBars(HrDirectoryState state) {
    if (state.employees.isEmpty) return const [];
    int teachers = 0;
    int kitchen = 0;
    int support = 0;
    int office = 0;
    for (final emp in state.employees) {
      final role = emp.payrollRole.isNotEmpty ? emp.payrollRole : emp.position;
      if (role == 'teacher' || role == 'assistant_teacher') {
        teachers++;
      } else if (role == 'chef' || role == 'head_chef' || role == 'kitchen_helper') {
        kitchen++;
      } else if (role == 'guard' || role == 'security' || role == 'nurse' || role == 'cleaner') {
        support++;
      } else {
        office++;
      }
    }
    final total = state.employees.length;
    String pct(int count) => total == 0 ? '0%' : '${((count / total) * 100).round()}%';

    return [
      LucianBarDatum(
        shortLabel: 'GV',
        fullLabel: 'Khối Giáo viên',
        value: teachers.toDouble(),
        formattedValue: '$teachers người',
        deltaText: pct(teachers),
      ),
      LucianBarDatum(
        shortLabel: 'Bếp',
        fullLabel: 'Khối Bếp & Dinh dưỡng',
        value: kitchen.toDouble(),
        formattedValue: '$kitchen người',
        deltaText: pct(kitchen),
      ),
      LucianBarDatum(
        shortLabel: 'Hỗ trợ',
        fullLabel: 'Bảo vệ & Hỗ trợ',
        value: support.toDouble(),
        formattedValue: '$support người',
        deltaText: pct(support),
      ),
      LucianBarDatum(
        shortLabel: 'VP/BGH',
        fullLabel: 'Văn phòng & Quản lý',
        value: office.toDouble(),
        formattedValue: '$office người',
        deltaText: pct(office),
      ),
    ];
  }
}
