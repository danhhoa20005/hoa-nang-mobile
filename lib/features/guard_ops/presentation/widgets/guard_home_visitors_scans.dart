import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';

/// Lưới tác vụ trực cổng 3 cột (`HnQuickTileGrid`) + nhóm lối tắt cá nhân (`HnGroupedCard`).
class GuardQuickShortcutsStrip extends StatelessWidget {
  const GuardQuickShortcutsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    final tiles = <HnQuickTileItem>[
      if (isAnyTenantModuleEnabled(context, const [TenantModules.guard, TenantModules.pickups]))
        HnQuickTileItem(
          label: l10n.guardTileGatePickup,
          icon: Icons.qr_code_scanner_rounded,
          imageAsset: HoaNangKitAssets.modulePickup,
          tintContainer: sBg,
          tintForeground: sFg,
          onTap: () => context.go(AppPaths.guardGate),
        ),
      if (isTenantModuleEnabled(context, TenantModules.guard)) ...[
        HnQuickTileItem(
          label: l10n.guardTileVisitorsDeliveries,
          icon: Icons.badge_rounded,
          imageAsset: HoaNangKitAssets.moduleGateSecurity,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => context.go(AppPaths.guardLogs),
        ),
        HnQuickTileItem(
          label: l10n.guardTileSafetyShift,
          icon: Icons.report_problem_rounded,
          imageAsset: HoaNangKitAssets.moduleAllergyAlert,
          tintContainer: wBg,
          tintForeground: wFg,
          onTap: () => context.go(AppPaths.guardSafety),
        ),
      ],
      if (isTenantModuleEnabled(context, TenantModules.timekeeping))
        HnQuickTileItem(
          label: l10n.guardTileTimekeeping,
          icon: Icons.fingerprint_rounded,
          imageAsset: HoaNangKitAssets.moduleTimekeeping,
          tintContainer: pBg,
          tintForeground: pFg,
          onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.guard)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        HnQuickTileItem(
          label: l10n.guardTileSchedule,
          icon: Icons.calendar_month_rounded,
          imageAsset: HoaNangKitAssets.moduleCalendar,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.guard)),
        ),
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        HnQuickTileItem(
          label: l10n.guardNotifications,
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
                title: l10n.guardBoardTasksTitle,
                subtitle: l10n.guardBoardTasksSecuritySub,
                icon: Icons.assignment_turned_in_outlined,
                imageAsset: HoaNangKitAssets.moduleTasks,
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

/// Danh sách khách đang ở trong trường (chạm thẻ mở **G06 Chi tiết khách**) kèm nút **Check-out**.
class GuardInsideVisitorsSection extends StatelessWidget {
  const GuardInsideVisitorsSection({
    super.key,
    required this.visitors,
    required this.busy,
    required this.onCheckout,
    this.onOpenDetail,
  });

  final List<GuardVisitor> visitors;
  final bool busy;
  final ValueChanged<GuardVisitor> onCheckout;
  final ValueChanged<GuardVisitor>? onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (visitors.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: context.semantic.success),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.guardNoVisitorsInside)),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final v in visitors) ...[
          AppCard(
            onTap: onOpenDetail == null ? null : () => onOpenDetail!(v),
            semanticLabel: l10n.guardVisitorDetailViewSemantic(v.fullName),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(v.fullName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '${l10n.guardHostPrefix(v.hostName)}${v.organization.isEmpty ? '' : ' · ${v.organization}'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: l10n.guardCheckInAt(Formatters.time(v.checkInAt)),
                    tone: StatusTone.info,
                    dense: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(v.purpose, style: theme.textTheme.bodyMedium),
                if (v.badgeNumber.isNotEmpty || v.vehiclePlate.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    [
                      if (v.badgeNumber.isNotEmpty) l10n.guardBadgePrefix(v.badgeNumber),
                      if (v.vehiclePlate.isNotEmpty) l10n.guardVehiclePlatePrefix(v.vehiclePlate),
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.guardCheckoutVisitorBtn,
                  icon: Icons.logout_rounded,
                  variant: AppButtonVariant.outlined,
                  loading: busy,
                  onPressed: busy ? null : () => onCheckout(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

/// Dải sự kiện quét khuôn mặt / thẻ từ Hikvision gần nhất dạng [HnGroupedCard].
class GuardLiveScanStrip extends StatelessWidget {
  const GuardLiveScanStrip({super.key, required this.events});

  final List<GuardLiveScanEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (events.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.face_retouching_natural_rounded, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.guardNoLiveScans)),
          ],
        ),
      );
    }

    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);

    return HnGroupedCard(
      children: [
        for (final evt in events.take(6))
          HnGroupedRow(
            title: evt.fullName.isNotEmpty ? evt.fullName : evt.title,
            subtitle: [
              if (evt.message.isNotEmpty) evt.message,
              if (evt.className.isNotEmpty) evt.className,
              if (evt.deviceName.isNotEmpty) evt.deviceName,
            ].join(' · '),
            icon: evt.subjectType == 'STUDENT' ? Icons.child_care_rounded : Icons.face_rounded,
            imageAsset: evt.subjectType == 'STUDENT'
                ? HoaNangKitAssets.moduleProfile
                : HoaNangKitAssets.moduleGateSecurity,
            tintContainer: evt.subjectType == 'STUDENT' ? sBg : pBg,
            tintForeground: evt.subjectType == 'STUDENT' ? sFg : pFg,
            trailing: evt.occurredAt == null
                ? null
                : AppStatusChip(label: Formatters.time(evt.occurredAt), tone: StatusTone.neutral, dense: true),
          ),
      ],
    );
  }
}
