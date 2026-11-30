import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../app_update/presentation/bloc/app_update_bloc.dart';
import '../../../app_update/presentation/widgets/app_update_dialog.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../settings_routes.dart';
import '../bloc/settings_bloc.dart';
import '../widgets/account_menu_group.dart';
import '../widgets/account_preferences_card.dart';
import '../widgets/account_profile_card.dart';

/// Tab Tài khoản/Cá nhân dùng chung cho Phụ huynh (`/parent/account`) và Giáo viên (`/teacher/account`).
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  static const String appVersion = 'v0.1.0';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.select<AuthBloc, AuthSession?>((b) => b.state.session);
    final settings = context.watch<SettingsBloc>().state;
    final updateBloc = _maybeUpdateBloc(context);
    final updateState = updateBloc != null ? context.watch<AppUpdateBloc>().state : null;
    final displayVersion = updateState?.currentVersion.label ?? appVersion;
    final role = session?.user.role ?? UserRole.parent;
    final isTeacher = role == UserRole.teacher;

    return Scaffold(
      appBar: AppBar(title: Text(isTeacher ? l10n.navPersonal : l10n.navAccount)),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          if (session != null) AccountProfileCard(session: session),
          AppSectionHeader(title: isTeacher ? l10n.settingsSectionTeacher : l10n.settingsSectionParent),
          AccountMenuGroup(entries: isTeacher ? _teacherEntries(context) : _parentEntries(context)),
          AppSectionHeader(title: l10n.settingsSectionPreferences),
          AccountPreferencesCard(settings: settings),
          AppSectionHeader(title: l10n.settingsSectionSecuritySupport),
          AccountMenuGroup(
            entries: [
              AccountMenuEntry(
                icon: Icons.key_outlined,
                title: l10n.passwordTitle,
                onTap: () => context.push(AppPaths.changePassword),
              ),
              AccountMenuEntry(
                icon: Icons.privacy_tip_outlined,
                title: l10n.settingsPrivacy,
                onTap: () => context.push(SettingsPaths.privacyFor(role)),
              ),
              if (updateBloc != null && updateState != null) _buildUpdateEntry(context, updateBloc, updateState),
              AccountMenuEntry(
                icon: Icons.support_agent_outlined,
                title: l10n.settingsSupport,
                onTap: () => _showSupportDialog(context, session?.tenant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.authLogout,
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.danger,
            onPressed: () => _confirmLogout(context),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Text(
              l10n.settingsAppVersion(displayVersion),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  static AppUpdateBloc? _maybeUpdateBloc(BuildContext context) {
    try {
      return context.read<AppUpdateBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  AccountMenuEntry _buildUpdateEntry(BuildContext context, AppUpdateBloc bloc, AppUpdateState state) {
    final l10n = context.l10n;
    final subtitle = switch (state.status) {
      AppUpdateStatus.checking => l10n.updateChecking,
      AppUpdateStatus.available when state.release != null => l10n.updateCheckSubtitleAvailable(state.release!.tagName),
      AppUpdateStatus.downloading => l10n.updateDownloadingProgress((state.progress * 100).round().clamp(0, 100)),
      _ => l10n.updateCheckSubtitleUpToDate(state.currentVersion.label),
    };
    final trailing = state.status == AppUpdateStatus.checking
        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : state.hasUpdate && state.release != null
        ? AppStatusChip(label: state.release!.tagName, tone: StatusTone.primary, dense: true)
        : null;
    return AccountMenuEntry(
      icon: Icons.system_update_outlined,
      title: l10n.updateCheckTitle,
      subtitle: subtitle,
      trailing: trailing,
      onTap: state.status == AppUpdateStatus.checking
          ? null
          : () {
              if (state.hasUpdate && state.release != null) {
                showAppUpdateDialog(context, bloc: bloc);
              } else {
                bloc.add(const AppUpdateManualChecked());
              }
            },
    );
  }

  List<AccountMenuEntry> _parentEntries(BuildContext context) {
    final l10n = context.l10n;
    return [
      if (isTenantModuleEnabled(context, TenantModules.students))
        AccountMenuEntry(
          icon: Icons.child_care_outlined,
          title: l10n.settingsChildProfile,
          onTap: () => context.push('/parent/profile'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.students))
        AccountMenuEntry(
          icon: Icons.health_and_safety_outlined,
          title: l10n.settingsChildHealth,
          onTap: () => context.push('/parent/health'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.attendance))
        AccountMenuEntry(
          icon: Icons.event_busy_outlined,
          title: l10n.leaveRequestsTitle,
          onTap: () => context.push('/parent/leave-requests'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.feedback))
        AccountMenuEntry(
          icon: Icons.edit_note_outlined,
          title: l10n.settingsProfileRequests,
          onTap: () => context.push('/parent/profile-requests'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.feedback))
        AccountMenuEntry(
          icon: Icons.rate_review_outlined,
          title: l10n.settingsFeedback,
          onTap: () => context.push('/parent/feedback'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.finance))
        AccountMenuEntry(
          icon: Icons.receipt_long_outlined,
          title: l10n.settingsTuition,
          onTap: () => context.push('/parent/tuition'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        AccountMenuEntry(
          icon: Icons.notifications_none_rounded,
          title: l10n.settingsNotifications,
          onTap: () => context.push(NotificationsPaths.parent),
        ),
      if (isTenantModuleEnabled(context, TenantModules.chat))
        AccountMenuEntry(
          icon: Icons.campaign_outlined,
          title: l10n.settingsClassAnnouncements,
          onTap: () => context.push(AnnouncementsPaths.parentList),
        ),
    ];
  }

  List<AccountMenuEntry> _teacherEntries(BuildContext context) {
    final l10n = context.l10n;
    return [
      if (isTenantModuleEnabled(context, TenantModules.timekeeping))
        AccountMenuEntry(
          icon: Icons.fingerprint_rounded,
          title: l10n.settingsTimekeeping,
          onTap: () => context.push('/teacher/timekeeping'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        AccountMenuEntry(
          icon: Icons.calendar_month_outlined,
          title: l10n.settingsSchedule,
          onTap: () => context.push('/teacher/schedule'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        AccountMenuEntry(
          icon: Icons.fact_check_outlined,
          title: l10n.settingsTimesheets,
          onTap: () => context.push('/teacher/timesheets'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        AccountMenuEntry(
          icon: Icons.payments_outlined,
          title: l10n.settingsPayroll,
          onTap: () => context.push('/teacher/payroll'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        AccountMenuEntry(
          icon: Icons.event_busy_outlined,
          title: l10n.settingsStaffLeave,
          onTap: () => context.push('/teacher/staff-leave'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.hr))
        AccountMenuEntry(
          icon: Icons.announcement_outlined,
          title: l10n.settingsInternalNotices,
          onTap: () => context.push('/teacher/internal-notices'),
        ),
      if (isTenantModuleEnabled(context, TenantModules.notifications))
        AccountMenuEntry(
          icon: Icons.notifications_none_rounded,
          title: l10n.settingsNotifications,
          onTap: () => context.push(NotificationsPaths.teacher),
        ),
      if (isTenantModuleEnabled(context, TenantModules.chat))
        AccountMenuEntry(
          icon: Icons.campaign_outlined,
          title: l10n.settingsClassAnnouncements,
          onTap: () => context.push(AnnouncementsPaths.teacherList),
        ),
    ];
  }

  Future<void> _showSupportDialog(BuildContext context, Tenant? tenant) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsSupport),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tenant != null) ...[
              Text(l10n.settingsSupportSchool(tenant.name, tenant.code), style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
            ],
            // SECURITY/HONESTY: Không bịa số điện thoại hoặc email nhà trường khi backend chưa cung cấp.
            Text(l10n.settingsSupportMessage),
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.commonClose))],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.authLogout,
      message: l10n.authLogoutConfirm,
      confirmLabel: l10n.authLogout,
      destructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }
}
