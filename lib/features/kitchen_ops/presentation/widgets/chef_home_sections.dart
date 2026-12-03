import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';
import 'chef_reconciliation_review_section.dart';
import 'chef_serving_action_sheets.dart';

/// Khối checklist tiến độ phục vụ suất ăn ngày (**Lucian #014**), tách bạch với kiểm thực ATTP 3 bước.
class ChefHomeChecklistSection extends StatelessWidget {
  const ChefHomeChecklistSection({super.key, required this.state, this.onOpenServingsBreakdown});

  final ChefDailyState state;
  final VoidCallback? onOpenServingsBreakdown;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final classes = state.servingPlan?.classBreakdown ?? const <ClassroomServingPlan>[];
    final confirmedClasses = state.servingPlan?.confirmedClassCount ?? 0;
    final attendanceDone = classes.isNotEmpty && (state.servingPlan?.missingAttendanceClasses.isEmpty ?? true);
    final cookedDone = state.totalPlanned > 0 && state.totalCooked >= state.totalPlanned;
    final deliveredDone = state.totalPlanned > 0 && state.totalDelivered >= state.totalPlanned;

    return LucianChecklistCard(
      title: 'Tiến độ phục vụ suất ăn hôm nay',
      subtitle: 'Theo dõi điểm danh, nấu suất và bàn giao từng lớp',
      allDoneSubtitle: 'Hoàn tất đủ 3 chặng phục vụ suất ăn hôm nay',
      items: [
        LucianChecklistItem(
          id: 'step-1',
          title: 'Bước 1 · Đủ điểm danh các lớp',
          subtitle: attendanceDone
              ? 'Toàn bộ ${classes.length} lớp đã chốt điểm danh hôm nay'
              : '$confirmedClasses/${classes.length} lớp đã chốt · còn lớp chưa hoàn tất điểm danh',
          completed: attendanceDone,
          tag: 'Đủ điểm danh',
          tagColor: sem.info,
          onTap: onOpenServingsBreakdown,
        ),
        LucianChecklistItem(
          id: 'step-2',
          title: 'Bước 2 · Đã nấu suất ăn theo lớp',
          subtitle: 'Đã nấu ${state.totalCooked}/${state.totalPlanned} suất theo kế hoạch',
          completed: cookedDone,
          tag: 'Đã nấu suất',
          tagColor: sem.warning,
          onTap: onOpenServingsBreakdown,
        ),
        LucianChecklistItem(
          id: 'step-3',
          title: 'Bước 3 · Đã giao suất tới lớp & đối soát',
          subtitle: 'Đã giao ${state.totalDelivered}/${state.totalPlanned} suất · Lớp nhận: ${state.totalReceived}',
          completed: deliveredDone || state.isClosed,
          tag: 'Giao lớp',
          tagColor: sem.success,
          onTap: onOpenServingsBreakdown,
        ),
      ],
    );
  }
}

/// Lưới tác vụ nhà bếp 3 cột chuẩn Hoa Nắng.
class ChefQuickActionsGrid extends StatelessWidget {
  const ChefQuickActionsGrid({super.key, this.onOpenAllergyDirectory});

  final VoidCallback? onOpenAllergyDirectory;

  @override
  Widget build(BuildContext context) {
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    final items = <HnQuickTileItem>[
      if (onOpenAllergyDirectory != null)
        HnQuickTileItem(
          label: 'Sổ dị ứng',
          icon: Icons.no_meals_rounded,
          tintContainer: dBg,
          tintForeground: dFg,
          onTap: onOpenAllergyDirectory!,
        ),
      if (isTenantModuleEnabled(context, TenantModules.nutrition))
        HnQuickTileItem(
          label: 'Thực đơn',
          icon: Icons.calendar_view_week_rounded,
          imageAsset: HoaNangKitAssets.moduleCalendar,
          tintContainer: wBg,
          tintForeground: wFg,
          onTap: () => context.go(AppPaths.chefMenus),
        ),
      if (isAnyTenantModuleEnabled(context, const [TenantModules.nutrition, TenantModules.procurement]))
        HnQuickTileItem(
          label: 'Kho & ATTP',
          icon: Icons.verified_user_rounded,
          imageAsset: HoaNangKitAssets.moduleHealth,
          tintContainer: sBg,
          tintForeground: sFg,
          onTap: () => context.go(AppPaths.chefInventory),
        ),
      if (isTenantModuleEnabled(context, TenantModules.reports))
        HnQuickTileItem(
          label: 'Nhiệm vụ',
          icon: Icons.assignment_turned_in_rounded,
          imageAsset: HoaNangKitAssets.moduleLearning,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => context.go(AppPaths.chefTasks),
        ),
      if (isTenantModuleEnabled(context, TenantModules.timekeeping))
        HnQuickTileItem(
          label: 'Chấm công',
          icon: Icons.fingerprint_rounded,
          imageAsset: HoaNangKitAssets.moduleAttendance,
          tintContainer: pBg,
          tintForeground: pFg,
          onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.chef)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        HnQuickTileItem(
          label: 'Lịch làm việc',
          icon: Icons.calendar_month_rounded,
          imageAsset: HoaNangKitAssets.moduleSchool,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.chef)),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return HnQuickTileGrid(items: items);
  }
}

/// Thẻ chốt đối soát suất ăn cuối ngày (kèm bảng rà soát chênh lệch `CH10` & giữ nguyên khóa RBAC cho phụ bếp).
class ChefReconciliationFooterCard extends StatelessWidget {
  const ChefReconciliationFooterCard({
    super.key,
    required this.report,
    required this.isKitchenHelper,
    required this.isToday,
    required this.busy,
  });

  final KitchenReconciliationReport report;
  final bool isKitchenHelper;
  final bool isToday;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final bloc = context.read<ChefDailyBloc>();
    final closing = report.closing;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('Đối soát suất ăn cuối ngày', style: theme.textTheme.titleMedium),
            trailing: AppStatusChip(
              label: report.isClosed ? 'Đã chốt' : (report.canClose ? 'Sẵn sàng chốt' : 'Còn vướng mắc'),
              tone: report.isClosed ? StatusTone.success : (report.canClose ? StatusTone.info : StatusTone.warning),
              dense: true,
            ),
          ),
          if (!report.isClosed && report.blockers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            for (final b in report.blockers)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: semantic.warning),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(b, style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning)),
                    ),
                  ],
                ),
              ),
          ],
          if (report.rows.isNotEmpty || report.safety.isNotEmpty || report.stockMovements.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            ChefReconciliationReviewSection(report: report),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (report.isClosed)
            Text(
              'Ngày ${Formatters.dateKeyDisplay(report.dateKey)} đã được chốt sổ an toàn'
              '${closing?.closedAt != null ? ' lúc ${Formatters.dateTime(closing!.closedAt)}' : ''}.',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.success),
            )
          else if (isKitchenHelper)
            Text(
              'Thao tác chốt đối soát cuối ngày dành cho Bếp trưởng.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            AppButton(
              label: 'Chốt đối soát suất ăn',
              icon: Icons.lock_outline_rounded,
              loading: busy,
              onPressed: (!isToday || !report.canClose || busy)
                  ? null
                  : () => showCloseReconciliationSheet(context, bloc: bloc, report: report),
            ),
        ],
      ),
    );
  }
}

/// Nhóm lối tắt nhanh nhà bếp dạng [HnGroupedCard].
class ChefHomeShortcutsCard extends StatelessWidget {
  const ChefHomeShortcutsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);

    final rows = <Widget>[
      if (isAnyTenantModuleEnabled(context, const [TenantModules.nutrition, TenantModules.procurement]))
        HnGroupedRow(
          title: 'Sổ kiểm thực 3 bước & Lưu mẫu 24h',
          subtitle: 'Ghi nhận kiểm thực theo bữa và theo dõi khóa hủy 24 giờ',
          icon: Icons.fact_check_outlined,
          tintContainer: sBg,
          tintForeground: sFg,
          showChevron: true,
          onTap: () => context.go(AppPaths.chefInventory),
        ),
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        HnGroupedRow(
          title: 'Thông báo nhà bếp & hệ thống',
          subtitle: 'Cập nhật phê duyệt thực đơn, mua sắm và nhắc việc từ BGH',
          icon: Icons.notifications_active_outlined,
          tintContainer: pBg,
          tintForeground: pFg,
          showChevron: true,
          onTap: () => context.push(NotificationsPaths.forRole(UserRole.chef)),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return HnGroupedCard(children: rows);
  }
}
