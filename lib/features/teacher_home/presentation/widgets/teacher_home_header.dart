import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pastel_quick_tile.dart';
import '../../../../core/widgets/storybook_hero_banner.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';

/// Phần đầu màn hình Hôm nay giáo viên theo phong cách Hoa Nắng:
/// bầu trời xanh chàm – ngôi trường, lời chào, pill chọn lớp nổi và lưới Truy cập nhanh pastel.
class TeacherHomeHeader extends StatelessWidget {
  const TeacherHomeHeader({super.key, required this.unreadCount, this.lastUpdated, this.now});

  final int unreadCount;
  final DateTime? lastUpdated;
  final DateTime? now;

  Future<void> _openNotifications(BuildContext context) async {
    await context.push<void>(TeacherHomePaths.notifications);
    if (!context.mounted) return;
    try {
      context.read<TeacherHomeBloc>().add(const TeacherHomeRefreshed());
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test không có TeacherHomeBloc.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final current = now ?? SchoolTime.now();
    final teacherName = context.select<AuthBloc, String>((b) => b.state.session?.user.displayName ?? '');
    final greeting = '${_greetingForHour(context, current.hour)},';
    final bellLabel = unreadCount > 0
        ? l10n.teacherHomeNotificationsUnread(unreadCount)
        : l10n.teacherHomeNotificationsTooltip;
    final canChat = isTenantModuleEnabled(context, TenantModules.chat);

    return StorybookHeroBanner(
      isTeacher: true,
      greeting: greeting,
      displayName: teacherName.isEmpty ? l10n.teacherHomeTitle : teacherName,
      schoolSubtitle: Formatters.weekdayDate(current, locale),
      switcherPill: const ClassSwitcher(maxWidth: null),
      unreadCount: unreadCount,
      notificationsTooltip: l10n.teacherHomeNotificationsTooltip,
      notificationsSemanticLabel: bellLabel,
      onNotificationsTap: () => _openNotifications(context),
      onChatTap: canChat ? () => context.go(TeacherHomePaths.messagesTab) : null,
      chatTooltip: l10n.parentHomeChatTooltip,
      overlappingCard: const TeacherQuickActionsSection(),
    );
  }

  String _greetingForHour(BuildContext context, int hour) {
    final l10n = context.l10n;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }
}

/// (f) Khối truy cập nhanh dạng lưới pastel tới các tác vụ thường ngày của giáo viên.
class TeacherQuickActionsSection extends StatelessWidget {
  const TeacherQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allActions = [
      (
        l10n.teacherHomeQuickAttendance,
        Icons.event_available_rounded,
        AppAssets.featureAttendance,
        QuickTileTone.mint,
        () => context.push(TeacherHomePaths.attendance),
        const [TenantModules.attendance],
      ),
      (
        l10n.teacherHomeQuickCare,
        Icons.volunteer_activism_rounded,
        AppAssets.featureDailyCare,
        QuickTileTone.peach,
        // NOTE: Sổ chăm sóc là tab shell nên dùng `go` để chuyển nhánh thay vì push chồng.
        () => context.go(TeacherHomePaths.careTab),
        const [TenantModules.dailyCare],
      ),
      (
        l10n.teacherHomeQuickPickups,
        Icons.directions_walk_rounded,
        AppAssets.featurePickup,
        QuickTileTone.lavender,
        () => context.push(TeacherHomePaths.pickups),
        const [TenantModules.pickups],
      ),
      (
        l10n.teacherHomeQuickAnnouncement,
        Icons.campaign_rounded,
        AppAssets.featureAnnouncements,
        QuickTileTone.sky,
        () => context.push(TeacherHomePaths.announcementNew),
        TenantModules.announcementsAnyOf,
      ),
      (
        l10n.teacherHomeQuickMenu,
        Icons.restaurant_rounded,
        AppAssets.featureNutrition,
        QuickTileTone.rose,
        () => context.push(TeacherHomePaths.menu),
        const [TenantModules.nutrition],
      ),
      (
        l10n.teacherHomeQuickTimekeeping,
        Icons.fingerprint_rounded,
        AppAssets.featureStaffTimekeeping,
        QuickTileTone.periwinkle,
        () => context.push(TeacherHomePaths.timekeeping),
        const [TenantModules.hr],
      ),
    ];
    final items = [
      for (final (label, icon, svg, tone, onTap, modules) in allActions)
        if (isAnyTenantModuleEnabled(context, modules))
          PastelQuickAction(icon: icon, svgAsset: svg, label: label, tone: tone, onTap: onTap),
    ];

    return PastelQuickGridCard(items: items, maxColumns: 3, semanticLabel: l10n.teacherHomeQuickActionsTitle);
  }
}
