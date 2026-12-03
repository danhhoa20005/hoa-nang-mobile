import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';
import 'parent_hero_quick_pills.dart';

export 'parent_home_quick_access.dart';

/// Chọn lời chào theo giờ trường (UTC+7).
String greetingForHour(BuildContext context, int hour) {
  final l10n = context.l10n;
  if (hour < 12) return l10n.greetingMorning;
  if (hour < 18) return l10n.greetingAfternoon;
  return l10n.greetingEvening;
}

/// Thanh đầu trang ghim cố định của Phụ huynh (`50dp` chuẩn Facebook × Duolingo):
/// logo + tên trường Hoa Nắng bên trái, chuông thông báo và menu tài khoản gọn bên phải.
class ParentHomeTopBar extends StatelessWidget {
  const ParentHomeTopBar({
    super.key,
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onNavigate,
    required this.onSwitchTab,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canNotifications = isTenantModuleEnabled(context, TenantModules.notifications);
    final bellLabel = unreadCount > 0
        ? '${l10n.parentHomeNotificationsTooltip}, ${l10n.parentHomeUnreadCount(unreadCount)}'
        : l10n.parentHomeNotificationsTooltip;

    return HnManagementTopBar(
      title: 'Hoa Nắng',
      actions: [
        if (canNotifications)
          LucianBellButton(
            unreadCount: unreadCount,
            tooltip: l10n.parentHomeNotificationsTooltip,
            semanticLabel: bellLabel,
            onTap: onNotificationsTap,
          ),
        _AccountMenuTrigger(
          name: parentName.isNotEmpty ? parentName : l10n.settingsRoleParent,
          subtitle: schoolName,
          onOpenMenu: () {
            final canStudents = readTenantModuleEnabled(context, TenantModules.students);
            final canChat = readTenantModuleEnabled(context, TenantModules.chat);
            showLucianAccountMenu(
              context,
              name: parentName.isNotEmpty ? parentName : l10n.settingsRoleParent,
              subtitle: schoolName,
              items: [
                LucianAccountMenuItem(
                  label: l10n.settingsPersonalProfile,
                  icon: Icons.account_circle_outlined,
                  onTap: () => onNavigate(AppPaths.personalProfile),
                ),
                if (canStudents)
                  LucianAccountMenuItem(
                    label: l10n.settingsChildProfile,
                    icon: Icons.child_care_outlined,
                    onTap: () => onNavigate('/parent/profile'),
                  ),
                if (canChat)
                  LucianAccountMenuItem(
                    label: l10n.parentHomeChatTooltip,
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () => onSwitchTab(AppPaths.parentMessages),
                  ),
                LucianAccountMenuItem(
                  label: l10n.navAccount,
                  icon: Icons.settings_outlined,
                  dividerBefore: true,
                  onTap: () => onSwitchTab(AppPaths.parentAccount),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Đầu trang chủ phụ huynh chuẩn bố cục quản lý **Hoa Nắng (P01)**:
/// tiêu đề trang gọn (`HnPageHeading`), thẻ chọn bé (`HnContextSelectorCard`) và thẻ trạng thái (`HnStatusHeroCard`).
class ParentHomeStoryHero extends StatelessWidget {
  const ParentHomeStoryHero({
    super.key,
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onNavigate,
    required this.onSwitchTab,
    this.attendance,
    this.showAttendance = true,
    this.showTopBar = true,
    this.onAttendanceTap,
    this.onRetryAttendance,
    this.clock,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;
  final HomeSectionState<TodayAttendance>? attendance;
  final bool showAttendance;
  final bool showTopBar;
  final VoidCallback? onAttendanceTap;
  final VoidCallback? onRetryAttendance;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hour = SchoolTime.now(clock?.call()).hour;
    final greeting = greetingForHour(context, hour);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTopBar)
          ParentHomeTopBar(
            parentName: parentName,
            schoolName: schoolName,
            unreadCount: unreadCount,
            onNotificationsTap: onNotificationsTap,
            onNavigate: onNavigate,
            onSwitchTab: onSwitchTab,
          ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(
                eyebrow: greeting,
                title: parentName.isNotEmpty ? parentName : l10n.navHome,
                subtitle: schoolName.isNotEmpty ? schoolName : null,
              ),
              _ChildContextCard(onOpenProfile: () => onNavigate('/parent/profile')),
              if (showAttendance) ...[
                const SizedBox(height: AppSpacing.xs + 2),
                HnStaggerReveal(
                  index: 0,
                  slideY: 10,
                  child: _TodayStatusHero(
                    attendance: attendance,
                    onTap: onAttendanceTap ?? () => onNavigate('/parent/attendance'),
                    onRetry: onRetryAttendance,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs + 2),
              ParentHeroQuickPills(onNavigate: onNavigate, onSwitchTab: onSwitchTab),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountMenuTrigger extends StatelessWidget {
  const _AccountMenuTrigger({required this.name, required this.subtitle, required this.onOpenMenu});

  final String name;
  final String subtitle;
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    return Semantics(
      button: true,
      label: context.l10n.navAccount,
      child: AppPressScale(
        onTap: onOpenMenu,
        pressedScale: 0.92,
        child: InkResponse(
          onTap: onOpenMenu,
          radius: 24,
          child: SizedBox(
            width: AppSizes.minTouch,
            height: AppSizes.minTouch,
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: tactile.outlineSubtle, width: 1.5),
                ),
                child: ClipOval(child: AppAvatar(name: name, size: 34)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildContextCard extends StatelessWidget {
  const _ChildContextCard({required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
      builder: (context, state) {
        final child = state.selected;
        if (child == null) return const SizedBox.shrink();
        return HnContextSelectorCard(
          leading: AppAvatar(name: child.fullName, size: 38),
          title: child.fullName,
          subtitle: child.className.isNotEmpty ? child.className : null,
          semanticLabel: state.hasMultiple ? context.l10n.studentsSwitchChild : child.fullName,
          onTap: state.hasMultiple ? () => showChildPicker(context) : onOpenProfile,
          trailing: state.hasMultiple
              ? Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.unfold_more_rounded, size: 18, color: scheme.onPrimaryContainer),
                )
              : Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
        );
      },
    );
  }
}

class _TodayStatusHero extends StatelessWidget {
  const _TodayStatusHero({required this.attendance, required this.onTap, this.onRetry});

  final HomeSectionState<TodayAttendance>? attendance;
  final VoidCallback onTap;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final status = attendance?.status ?? LoadStatus.initial;

    if (status == LoadStatus.loading || status == LoadStatus.initial) {
      return const AppCard(child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 1));
    }
    if (status == LoadStatus.failure && attendance?.failure != null) {
      return AppCard(
        child: AppErrorState(failure: attendance!.failure!, onRetry: onRetry ?? onTap, compact: true),
      );
    }

    final data = attendance?.data;
    final pres = StatusPresentation.attendance(context, data?.status);
    final checkIn = data?.checkInTime != null ? Formatters.time(data!.checkInTime, locale) : null;
    final checkOut = data?.checkOutTime != null ? Formatters.time(data!.checkOutTime, locale) : null;

    final subtitle = switch ((checkIn, checkOut)) {
      (final String ci, final String co) => '${l10n.parentHomeCheckIn(ci)} · ${l10n.parentHomeCheckOut(co)}',
      (final String ci, null) => l10n.parentHomeCheckIn(ci),
      (null, final String co) => l10n.parentHomeCheckOut(co),
      (null, null) => data != null && data.note.isNotEmpty ? data.note : l10n.parentHomeAttendanceEmpty,
    };

    final heroTone = switch (data?.status) {
      'absent' => HnHeroTone.danger,
      'late' || 'absent_permission' => HnHeroTone.warm,
      null => HnHeroTone.info,
      _ => HnHeroTone.mint,
    };

    return HnStatusHeroCard(
      eyebrow: l10n.parentHomeAttendanceTitle,
      badge: AppSvg(asset: AppAssets.featureAttendance, size: 16, fallbackIcon: pres.icon),
      headline: pres.label,
      subtitle: subtitle,
      tone: heroTone,
      mascotAsset: HoaNangKitAssets.glassFullBody,
      onTap: onTap,
      footer: (data != null && data.note.isNotEmpty && (checkIn != null || checkOut != null))
          ? Text(
              data.note,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : null,
    );
  }
}
