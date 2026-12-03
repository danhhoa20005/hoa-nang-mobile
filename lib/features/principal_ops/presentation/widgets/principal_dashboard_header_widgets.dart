import 'package:flutter/material.dart';

import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_rolling_banner.dart';
import '../../domain/entities/principal_dashboard_entities.dart';

/// Biểu ngữ cảnh báo chế độ khẩn cấp đang kích hoạt tại cổng trường (**Lucian #072**).
class EmergencyActiveBanner extends StatelessWidget {
  const EmergencyActiveBanner({super.key, required this.emergency, required this.busy, required this.onResolve});

  final EmergencyModeInfo emergency;
  final bool busy;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final details = emergency.activatedByName.isNotEmpty
        ? 'Kích hoạt bởi: ${emergency.activatedByName}'
              '${emergency.activatedAt != null ? ' · ${Formatters.dateTime(emergency.activatedAt)}' : ''}'
        : null;

    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.emergency_rounded,
      title: 'KHẨN CẤP: ${emergency.title}',
      message: emergency.instructions,
      details: details,
      detailsLabel: 'Thông tin kích hoạt',
      action: AppButton(
        label: 'Kết thúc khẩn cấp',
        icon: Icons.verified_user_outlined,
        variant: AppButtonVariant.danger,
        loading: busy,
        onPressed: busy ? null : onResolve,
      ),
    );
  }
}

/// Dải thông báo ưu tiên điều hành (**Lucian #073**, `autoRotate: false`) tổng hợp từ `PrincipalAlerts`.
class PrincipalUrgentRollingBanner extends StatelessWidget {
  const PrincipalUrgentRollingBanner({
    super.key,
    required this.alerts,
    required this.isVicePrincipal,
    required this.onOpenApprovals,
    required this.onOpenOperations,
  });

  final PrincipalAlerts alerts;
  final bool isVicePrincipal;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenOperations;

  @override
  Widget build(BuildContext context) {
    final messages = <LucianBannerMessage>[
      if (alerts.openSecurityIncidents > 0)
        LucianBannerMessage(
          tag: 'AN NINH',
          title: '${alerts.openSecurityIncidents} sự cố an ninh cổng đang mở',
          subtitle: 'Mở tab Điều hành để tiếp nhận và theo dõi xử lý.',
          onTap: onOpenOperations,
        ),
      if (alerts.missingTeacherTotal > 0)
        LucianBannerMessage(
          tag: 'NHÂN SỰ',
          title: 'Thiếu ${alerts.missingTeacherTotal} giáo viên đứng lớp hôm nay',
          subtitle: 'Kiểm tra phân công lớp học và điều phối nhân sự thay thế.',
          onTap: onOpenOperations,
        ),
      if (alerts.mealDiscrepanciesCount > 0)
        LucianBannerMessage(
          tag: 'BẾP ĂN',
          title: 'Có ${alerts.mealDiscrepanciesCount} sai lệch suất ăn bán trú',
          subtitle: 'Đối chiếu thực đơn và số suất thực nhận tại các lớp.',
          onTap: onOpenApprovals,
        ),
      for (final item in alerts.overdueItems)
        if (!isVicePrincipal || (item.type != 'payroll' && item.type != 'refund' && item.type != 'expense'))
          LucianBannerMessage(
            tag: 'QUÁ HẠN',
            title: '${item.typeLabel}: ${item.title}',
            subtitle: 'Quá hạn ${item.daysOverdue} ngày — cần xử lý ưu tiên.',
            onTap: onOpenApprovals,
          ),
    ];

    if (messages.isEmpty) return const SizedBox.shrink();
    return LucianRollingBanner(messages: messages, autoRotate: false, onTapAll: onOpenApprovals);
  }
}

/// Lưới tác vụ điều hành nhanh 3 cột chuẩn Hoa Nắng ([HnQuickTileGrid]).
class PrincipalQuickActionsRow extends StatelessWidget {
  const PrincipalQuickActionsRow({
    super.key,
    required this.onOpenTasks,
    required this.onOpenClassAnnouncements,
    required this.onOpenNotifications,
    required this.onSendDirective,
    this.onOpenApprovals,
    this.onOpenOperations,
    this.onOpenReports,
    this.pendingApprovalsCount = 0,
    this.showInternalDirective = true,
  });

  final VoidCallback onOpenTasks;
  final VoidCallback onOpenClassAnnouncements;
  final VoidCallback onOpenNotifications;
  final VoidCallback onSendDirective;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenOperations;
  final VoidCallback? onOpenReports;
  final int pendingApprovalsCount;
  final bool showInternalDirective;

  @override
  Widget build(BuildContext context) {
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    final items = <HnQuickTileItem>[
      if (onOpenApprovals != null)
        HnQuickTileItem(
          label: 'Phê duyệt',
          icon: Icons.fact_check_rounded,
          imageAsset: HoaNangKitAssets.moduleFees,
          tintContainer: wBg,
          tintForeground: wFg,
          badge: pendingApprovalsCount > 0 ? '$pendingApprovalsCount' : null,
          onTap: onOpenApprovals!,
        ),
      if (onOpenOperations != null)
        HnQuickTileItem(
          label: 'Điều hành',
          icon: Icons.school_rounded,
          imageAsset: HoaNangKitAssets.moduleSchool,
          tintContainer: sBg,
          tintForeground: sFg,
          onTap: onOpenOperations!,
        ),
      if (onOpenReports != null)
        HnQuickTileItem(
          label: 'Báo cáo',
          icon: Icons.bar_chart_rounded,
          imageAsset: HoaNangKitAssets.moduleGrowth,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: onOpenReports!,
        ),
      HnQuickTileItem(
        label: 'Giao việc',
        icon: Icons.assignment_ind_rounded,
        imageAsset: HoaNangKitAssets.moduleCalendar,
        tintContainer: pBg,
        tintForeground: pFg,
        onTap: onOpenTasks,
      ),
      HnQuickTileItem(
        label: 'Thông báo lớp',
        icon: Icons.campaign_rounded,
        imageAsset: HoaNangKitAssets.moduleMessages,
        tintContainer: iBg,
        tintForeground: iFg,
        onTap: onOpenClassAnnouncements,
      ),
      if (showInternalDirective)
        HnQuickTileItem(
          label: 'Chỉ đạo nội bộ',
          icon: Icons.record_voice_over_rounded,
          imageAsset: HoaNangKitAssets.moduleNotifications,
          tintContainer: dBg,
          tintForeground: dFg,
          onTap: onSendDirective,
        )
      else
        HnQuickTileItem(
          label: 'Thông báo',
          icon: Icons.notifications_active_rounded,
          imageAsset: HoaNangKitAssets.moduleNotifications,
          tintContainer: context.semantic.warningContainer,
          tintForeground: context.semantic.warning,
          onTap: onOpenNotifications,
        ),
    ];

    return HnQuickTileGrid(items: items);
  }
}
