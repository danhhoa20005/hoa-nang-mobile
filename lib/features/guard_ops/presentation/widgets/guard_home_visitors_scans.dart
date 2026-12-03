import 'package:flutter/material.dart';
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
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';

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
    final theme = Theme.of(context);
    if (visitors.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: context.semantic.success),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: Text('Hiện không có khách ngoài nào đang ở trong khuôn viên trường.')),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final v in visitors) ...[
          AppCard(
            onTap: onOpenDetail == null ? null : () => onOpenDetail!(v),
            semanticLabel: 'Xem chi tiết khách ${v.fullName}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(v.fullName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    'Gặp: ${v.hostName}${v.organization.isEmpty ? '' : ' · ${v.organization}'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: 'Vào ${Formatters.time(v.checkInAt)}',
                    tone: StatusTone.info,
                    dense: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(v.purpose, style: theme.textTheme.bodyMedium),
                if (v.badgeNumber.isNotEmpty || v.vehiclePlate.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (v.badgeNumber.isNotEmpty) 'Thẻ: ${v.badgeNumber}',
                      if (v.vehiclePlate.isNotEmpty) 'Biển số: ${v.vehiclePlate}',
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Check-out khách rời trường',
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
    final theme = Theme.of(context);
    if (events.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.face_retouching_natural_rounded, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: Text('Chưa ghi nhận lượt quét khuôn mặt gần đây từ thiết bị cổng.')),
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
