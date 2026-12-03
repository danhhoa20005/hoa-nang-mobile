import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/guard_dashboard_bloc.dart';

export 'guard_home_visitors_scans.dart';

/// Cụm thao tác 1 chạm ưu tiên ngay đầu trang trực cổng (JTBD: tìm trẻ/người đón & báo cáo sự cố).
class GuardPrimaryActionsBar extends StatelessWidget {
  const GuardPrimaryActionsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final canGate = isAnyTenantModuleEnabled(context, const [TenantModules.guard, TenantModules.pickups]);
    final canSafety = isTenantModuleEnabled(context, TenantModules.guard);
    if (!canGate && !canSafety) return const SizedBox.shrink();

    final lookupBtn = AppButton(
      label: 'Tìm trẻ / người đón',
      icon: Icons.person_search_rounded,
      variant: AppButtonVariant.primary,
      onPressed: () => context.go(AppPaths.guardGate),
    );
    final incidentBtn = AppButton(
      label: 'Báo cáo sự cố',
      icon: Icons.report_problem_outlined,
      variant: AppButtonVariant.outlined,
      onPressed: () => context.go(AppPaths.guardSafety),
    );

    if (canGate && !canSafety) return lookupBtn;
    if (!canGate && canSafety) return incidentBtn;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 310 || MediaQuery.textScalerOf(context).scale(1) >= 1.5;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              lookupBtn,
              const SizedBox(height: AppSpacing.xs),
              incidentBtn,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: lookupBtn),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: incidentBtn),
          ],
        );
      },
    );
  }
}

/// Khối tổng quan an ninh cổng (`HnStatusHeroCard` mint + `HnStatStrip` **Lucian #098**) cho Bảo vệ.
class GuardKpiGrid extends StatelessWidget {
  const GuardKpiGrid({super.key, required this.state});

  final GuardDashboardState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final heroTitleColor = isDark ? const Color(0xFFECFDF3) : const Color(0xFF1D4F2B);
    final hasEmergency = state.activeEmergency?.isActive ?? false;
    final headlineText = '${state.visitorsInsideCount} khách đang trong trường';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: hasEmergency ? HnHeroTone.danger : HnHeroTone.mint,
          eyebrow: 'TRẠNG THÁI AN NINH CỔNG',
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
                color: hasEmergency ? sem.danger : heroTitleColor,
                letterSpacing: -0.45,
              ),
            ),
          ),
          subtitle:
              '${state.openIncidentsCount} sự cố đang mở · ${state.todayDeliveriesCount} xe giao hàng · '
              '${state.pendingHandoversCount} bàn giao chờ nhận',
          badge: AppStatusChip(
            label: state.openIncidentsCount > 0 ? 'Cần chú ý' : 'Ổn định',
            tone: state.openIncidentsCount > 0 ? StatusTone.warning : StatusTone.success,
            dense: true,
          ),
          mascotAsset: HoaNangKitAssets.mascotSearching,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(
              label: 'Khách trong trường',
              value: '${state.visitorsInsideCount}',
              accentColor: state.visitorsInsideCount > 0 ? sem.info : theme.colorScheme.onSurface,
              onTap: () => context.go(AppPaths.guardLogs),
            ),
            HnStatItem(
              label: 'Sự cố mở',
              value: '${state.openIncidentsCount}',
              accentColor: state.openIncidentsCount > 0 ? sem.danger : sem.success,
              onTap: () => context.go(AppPaths.guardSafety),
            ),
            HnStatItem(
              label: 'Giao hàng',
              value: '${state.todayDeliveriesCount}',
              accentColor: state.insideDeliveriesCount > 0 ? sem.warning : theme.colorScheme.primary,
              onTap: () => context.go(AppPaths.guardLogs),
            ),
          ],
        ),
      ],
    );
  }
}

/// Thẻ checklist trực ca & kiểm tra cổng chuẩn **Lucian #014** có thể tích tương tác ngay trong ca.
class GuardShiftChecklistCard extends StatefulWidget {
  const GuardShiftChecklistCard({super.key, required this.state});

  final GuardDashboardState state;

  @override
  State<GuardShiftChecklistCard> createState() => _GuardShiftChecklistCardState();
}

class _GuardShiftChecklistCardState extends State<GuardShiftChecklistCard> {
  final Set<String> _checked = <String>{};

  void _toggle(String id) {
    setState(() {
      if (_checked.contains(id)) {
        _checked.remove(id);
      } else {
        _checked.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final gateScanActive = widget.state.liveEvents.isNotEmpty || _checked.contains('gate-device');
    final handoverClear = widget.state.pendingHandoversCount == 0 || _checked.contains('handover');
    final perimeterOk = _checked.contains('perimeter');

    return LucianChecklistCard(
      title: 'Checklist trực ca & kiểm tra cổng',
      subtitle: 'Chạm từng mục để xác nhận kiểm tra an ninh đầu ca',
      allDoneSubtitle: 'Đã hoàn tất kiểm tra an ninh đầu ca trực',
      items: [
        LucianChecklistItem(
          id: 'perimeter',
          title: 'Kiểm tra khóa cổng, rào chắn & khu vực đón trả',
          subtitle: 'Đảm bảo lối ra vào thông thoáng, an toàn cho trẻ',
          completed: perimeterOk,
          tag: 'Đầu ca',
          tagColor: sem.info,
          onTap: () => _toggle('perimeter'),
        ),
        LucianChecklistItem(
          id: 'gate-device',
          title: 'Kiểm tra thiết bị quét mặt Hikvision & thẻ khách',
          subtitle: widget.state.liveEvents.isNotEmpty
              ? 'Đã ghi nhận ${widget.state.liveEvents.length} lượt quét gần đây'
              : 'Chạm để xác nhận thiết bị cổng hoạt động bình thường',
          completed: gateScanActive,
          tag: 'Thiết bị',
          tagColor: sem.warning,
          onTap: () => _toggle('gate-device'),
        ),
        LucianChecklistItem(
          id: 'handover',
          title: 'Đối chiếu sổ bàn giao ca & chìa khóa',
          subtitle: widget.state.pendingHandoversCount > 0
              ? 'Còn ${widget.state.pendingHandoversCount} biên bản bàn giao chờ nhận'
              : 'Không còn biên bản bàn giao tồn đọng',
          completed: handoverClear,
          tag: 'Bàn giao',
          tagColor: sem.success,
          onTap: () => _toggle('handover'),
        ),
      ],
    );
  }
}

/// Lưới tác vụ trực cổng 3 cột (`HnQuickTileGrid`) + nhóm lối tắt cá nhân (`HnGroupedCard`).
class GuardQuickShortcutsStrip extends StatelessWidget {
  const GuardQuickShortcutsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    final tiles = <HnQuickTileItem>[
      if (isAnyTenantModuleEnabled(context, const [TenantModules.guard, TenantModules.pickups]))
        HnQuickTileItem(
          label: 'Đón trẻ & QR',
          icon: Icons.qr_code_scanner_rounded,
          imageAsset: HoaNangKitAssets.moduleAttendance,
          tintContainer: sBg,
          tintForeground: sFg,
          onTap: () => context.go(AppPaths.guardGate),
        ),
      if (isTenantModuleEnabled(context, TenantModules.guard)) ...[
        HnQuickTileItem(
          label: 'Khách & Hàng',
          icon: Icons.badge_rounded,
          imageAsset: HoaNangKitAssets.moduleSchool,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => context.go(AppPaths.guardLogs),
        ),
        HnQuickTileItem(
          label: 'Sự cố & Ca',
          icon: Icons.report_problem_rounded,
          imageAsset: HoaNangKitAssets.moduleHealth,
          tintContainer: wBg,
          tintForeground: wFg,
          onTap: () => context.go(AppPaths.guardSafety),
        ),
      ],
      if (isTenantModuleEnabled(context, TenantModules.timekeeping))
        HnQuickTileItem(
          label: 'Chấm công',
          icon: Icons.fingerprint_rounded,
          imageAsset: HoaNangKitAssets.moduleGrowth,
          tintContainer: pBg,
          tintForeground: pFg,
          onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.guard)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        HnQuickTileItem(
          label: 'Lịch trực',
          icon: Icons.calendar_month_rounded,
          imageAsset: HoaNangKitAssets.moduleCalendar,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.guard)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        HnQuickTileItem(
          label: 'Thông báo',
          icon: Icons.notifications_rounded,
          imageAsset: HoaNangKitAssets.moduleNotifications,
          tintContainer: wBg,
          tintForeground: wFg,
          onTap: () => context.push(NotificationsPaths.forRole(UserRole.guard)),
        ),
    ];
    final hasTasks = isTenantModuleEnabled(context, TenantModules.reports);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tiles.isNotEmpty) HnQuickTileGrid(items: tiles),
        if (hasTasks) ...[
          const SizedBox(height: AppSpacing.sm),
          HnGroupedCard(
            children: [
              HnGroupedRow(
                title: 'Nhiệm vụ Ban Giám hiệu',
                subtitle: 'Xem công việc phân công cho tổ bảo vệ trong ngày',
                icon: Icons.assignment_turned_in_outlined,
                tintContainer: pBg,
                tintForeground: pFg,
                showChevron: true,
                onTap: () => context.push(StaffTasksPaths.forRole(UserRole.guard)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
