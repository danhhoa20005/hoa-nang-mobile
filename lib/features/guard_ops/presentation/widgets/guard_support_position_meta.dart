import 'package:flutter/material.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Lối tắt nghiệp vụ hằng ngày cho nhân viên hỗ trợ không trực cổng.
class GuardSupportShortcut {
  const GuardSupportShortcut({
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.tone,
    required this.route,
    this.requiredModule,
    this.requiredAnyOf,
  });

  final String title;
  final String subtitle;
  final String asset;
  final StatusTone tone;
  final String route;
  final String? requiredModule;
  final List<String>? requiredAnyOf;

  static List<GuardSupportShortcut> defaults() => [
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutTimekeepingTitle(),
      subtitle: PureL10n.pGuardSupportShortcutTimekeepingSub(),
      asset: HoaNangKitAssets.moduleTimekeeping,
      tone: StatusTone.primary,
      route: StaffTimekeepingPaths.timekeepingFor(UserRole.guard),
      requiredModule: TenantModules.timekeeping,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutScheduleTitle(),
      subtitle: PureL10n.pGuardSupportShortcutScheduleSub(),
      asset: HoaNangKitAssets.moduleCalendar,
      tone: StatusTone.success,
      route: StaffTimekeepingPaths.scheduleFor(UserRole.guard),
      requiredModule: TenantModules.hr,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutTimesheetTitle(),
      subtitle: PureL10n.pGuardSupportShortcutTimesheetSub(),
      asset: HoaNangKitAssets.moduleTimesheets,
      tone: StatusTone.info,
      route: StaffTimekeepingPaths.timesheetsFor(UserRole.guard),
      requiredAnyOf: TenantModules.hrInternalAnyOf,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutPayrollTitle(),
      subtitle: PureL10n.pGuardSupportShortcutPayrollSub(),
      asset: HoaNangKitAssets.modulePayroll,
      tone: StatusTone.primary,
      route: StaffPayrollPaths.payrollFor(UserRole.guard),
      requiredModule: TenantModules.hr,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutLeaveTitle(),
      subtitle: PureL10n.pGuardSupportShortcutLeaveSub(),
      asset: HoaNangKitAssets.moduleStaffLeave,
      tone: StatusTone.warning,
      route: StaffPayrollPaths.staffLeaveFor(UserRole.guard),
      requiredModule: TenantModules.hr,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutInternalNoticeTitle(),
      subtitle: PureL10n.pGuardSupportShortcutInternalNoticeSub(),
      asset: HoaNangKitAssets.moduleInternalNews,
      tone: StatusTone.info,
      route: StaffTimekeepingPaths.internalNoticesFor(UserRole.guard),
      requiredAnyOf: TenantModules.hrInternalAnyOf,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutTasksTitle(),
      subtitle: PureL10n.pGuardSupportShortcutTasksSub(),
      asset: HoaNangKitAssets.moduleTasks,
      tone: StatusTone.success,
      route: StaffTasksPaths.forRole(UserRole.guard),
      requiredModule: TenantModules.reports,
    ),
    GuardSupportShortcut(
      title: PureL10n.pGuardSupportShortcutNotifsTitle(),
      subtitle: PureL10n.pGuardSupportShortcutNotifsSub(),
      asset: HoaNangKitAssets.moduleNotifications,
      tone: StatusTone.warning,
      route: NotificationsPaths.forRole(UserRole.guard),
      requiredModule: TenantModules.notifications,
    ),
  ];
}

/// Cấu hình huy hiệu chức danh và nhắc việc hằng ngày theo vị trí nhân viên hỗ trợ.
class GuardSupportPositionMeta {
  const GuardSupportPositionMeta({
    required this.badgeLabel,
    required this.badgeIcon,
    required this.subtitle,
    required this.iconAsset,
    required this.checklistTitle,
    required this.checklist,
  });

  final String badgeLabel;
  final IconData badgeIcon;
  final String subtitle;
  final String iconAsset;
  final String checklistTitle;
  final List<String> checklist;

  static GuardSupportPositionMeta fromPosition(String position) => switch (position) {
    'nurse' => GuardSupportPositionMeta(
      badgeLabel: PureL10n.pGuardSupportNurseBadge(),
      badgeIcon: Icons.medical_services_outlined,
      subtitle: PureL10n.pGuardSupportNurseSub(),
      iconAsset: HoaNangKitAssets.moduleHealth,
      checklistTitle: PureL10n.pGuardSupportNurseChecklistTitle(),
      checklist: [
        PureL10n.pGuardSupportNurseCheck1(),
        PureL10n.pGuardSupportNurseCheck2(),
        PureL10n.pGuardSupportNurseCheck3(),
      ],
    ),
    'maintenance' => GuardSupportPositionMeta(
      badgeLabel: PureL10n.pGuardSupportMaintBadge(),
      badgeIcon: Icons.build_outlined,
      subtitle: PureL10n.pGuardSupportMaintSub(),
      iconAsset: HoaNangKitAssets.moduleSettings,
      checklistTitle: PureL10n.pGuardSupportMaintChecklistTitle(),
      checklist: [
        PureL10n.pGuardSupportMaintCheck1(),
        PureL10n.pGuardSupportMaintCheck2(),
        PureL10n.pGuardSupportMaintCheck3(),
      ],
    ),
    'driver' => GuardSupportPositionMeta(
      badgeLabel: PureL10n.pGuardSupportDriverBadge(),
      badgeIcon: Icons.directions_bus_outlined,
      subtitle: PureL10n.pGuardSupportDriverSub(),
      iconAsset: HoaNangKitAssets.moduleSchool,
      checklistTitle: PureL10n.pGuardSupportDriverChecklistTitle(),
      checklist: [
        PureL10n.pGuardSupportDriverCheck1(),
        PureL10n.pGuardSupportDriverCheck2(),
        PureL10n.pGuardSupportDriverCheck3(),
      ],
    ),
    _ => GuardSupportPositionMeta(
      badgeLabel: PureL10n.pGuardSupportCleanerBadge(),
      badgeIcon: Icons.cleaning_services_outlined,
      subtitle: PureL10n.pGuardSupportCleanerSub(),
      iconAsset: HoaNangKitAssets.moduleHome,
      checklistTitle: PureL10n.pGuardSupportCleanerChecklistTitle(),
      checklist: [
        PureL10n.pGuardSupportCleanerCheck1(),
        PureL10n.pGuardSupportCleanerCheck2(),
        PureL10n.pGuardSupportCleanerCheck3(),
      ],
    ),
  };
}
