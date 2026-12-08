import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/config/app_build_info.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../../../../core/widgets/safe_diagnostics_sheet.dart';
import '../../../app_update/domain/entities/app_release_info.dart';
import '../../../app_update/presentation/bloc/app_update_bloc.dart';
import '../../../app_update/presentation/widgets/app_update_dialog.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../settings_routes.dart';
import '../bloc/settings_bloc.dart';
import '../widgets/account_preferences_card.dart';
import '../widgets/account_profile_card.dart';
import '../widgets/facebook_menu_all_shortcuts.dart';
import '../widgets/facebook_menu_cards.dart';
import '../widgets/facebook_menu_catalog.dart';
import '../widgets/facebook_menu_header.dart';

typedef _K = HoaNangKitAssets;

/// Tab Tài khoản/Menu dùng chung cho cả 7 vai trò theo bố cục **Facebook Menu**:
/// thanh đầu trang (`Menu` + Cài đặt nhanh + Tìm kiếm tức thời) → thẻ hồ sơ người dùng →
/// dải ngang "Lối tắt của bạn" → lưới thẻ 2 cột đồng đều chiều cao ("Tất cả lối tắt" + Xem thêm) →
/// các nhóm Cài đặt hiển thị & Bảo mật/Hỗ trợ đóng mở mượt → nút Đăng xuất.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  static const String appVersion = AppBuildInfo.displayVersion;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _searchOpen = false;
  String _query = '';
  bool _showAllShortcuts = true;
  bool _prefsExpanded = true;
  bool _securityExpanded = true;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        _query = '';
      }
    });
    _scrollToTop();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.select<AuthBloc, AuthSession?>((b) => b.state.session);
    final isSigningOut = context.select<AuthBloc, bool>((b) => b.state.isSigningOut);
    final role = session?.user.role ?? UserRole.unsupported;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    final quickItems = FacebookQuickRailCatalog.forRole(context, role, user: session?.user);
    final normalizedQuery = _query.trim().toLowerCase();
    final updateBloc = _maybeAppUpdateBloc(context);

    final scaffold = Scaffold(
      body: Column(
        children: [
          FacebookMenuTopBar(
            title: l10n.navMenu,
            searchOpen: _searchOpen,
            searchController: _searchController,
            onToggleSearch: isSigningOut ? () {} : _toggleSearch,
            onQueryChanged: _onQueryChanged,
            onOpenQuickMenu: (session == null || isSigningOut) ? null : () => _openQuickMenu(context, session),
          ),
          Expanded(
            child: IgnorePointer(
              ignoring: isSigningOut,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                  child: ListView(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs + 2, gutter, AppSpacing.xl),
                    children: [
                      if (session != null && normalizedQuery.isEmpty) ...[
                        AccountProfileCard(session: session, onTap: () => context.push(AppPaths.personalProfile)),
                        const SizedBox(height: AppSpacing.xs),
                      ],
                      if (quickItems.isNotEmpty && normalizedQuery.isEmpty) ...[
                        AppSectionHeader(title: l10n.settingsMenuYourShortcuts, topPadding: AppSpacing.sm),
                        FacebookQuickShortcutRail(items: quickItems),
                      ],
                      FacebookAllShortcutsView(
                        role: role,
                        query: _query,
                        initialVisibleCount: 8,
                        showAll: _showAllShortcuts,
                        onToggleShowAll: () => setState(() => _showAllShortcuts = !_showAllShortcuts),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FacebookExpandableSection(
                        icon: Icons.tune_rounded,
                        title: l10n.settingsSectionPreferences,
                        expanded: _prefsExpanded,
                        onToggle: () => setState(() => _prefsExpanded = !_prefsExpanded),
                        child: BlocBuilder<SettingsBloc, SettingsState>(
                          builder: (_, settings) => AccountPreferencesCard(settings: settings),
                        ),
                      ),
                      FacebookExpandableSection(
                        icon: Icons.shield_outlined,
                        title: l10n.settingsSectionSecuritySupport,
                        expanded: _securityExpanded,
                        onToggle: () => setState(() => _securityExpanded = !_securityExpanded),
                        child: HnGroupedCard(children: _securityRows(context, role, session)),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: l10n.authLogout,
                        icon: Icons.logout_rounded,
                        variant: AppButtonVariant.danger,
                        loading: isSigningOut,
                        onPressed: isSigningOut ? null : () => _confirmLogout(context),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _buildFooter(context, l10n.settingsAppVersion(AccountPage.appVersion)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (updateBloc == null) return scaffold;
    return BlocListener<AppUpdateBloc, AppUpdateState>(
      bloc: updateBloc,
      listenWhen: (a, b) => a.manualCheckResultTick != b.manualCheckResultTick,
      listener: (ctx, updateState) => _onManualUpdateResult(ctx, updateBloc, updateState),
      child: scaffold,
    );
  }

  AppUpdateBloc? _maybeAppUpdateBloc(BuildContext context) {
    try {
      return context.read<AppUpdateBloc>();
    } on ProviderNotFoundException {
      return sl.isRegistered<AppUpdateBloc>() ? sl<AppUpdateBloc>() : null;
    }
  }

  void _onManualUpdateResult(BuildContext context, AppUpdateBloc bloc, AppUpdateState updateState) {
    final l10n = context.l10n;
    switch (updateState.manualStatus) {
      case AppUpdateManualStatus.updateAvailable:
        final release = updateState.availableRelease;
        if (release == null) return;
        unawaited(
          showAppUpdateDialog(
            context,
            release: release,
            currentVersion: updateState.currentVersion,
            updateBloc: bloc,
            onRemindLater: () => bloc.add(AppUpdateDismissed(release.version)),
          ),
        );
      case AppUpdateManualStatus.upToDate:
        final versionLabel = 'v${AppReleaseInfo.normalizeVersion(updateState.currentVersion)}';
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsUpdateUpToDate(versionLabel))));
      case AppUpdateManualStatus.failed:
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsUpdateCheckFailed)));
      case AppUpdateManualStatus.idle:
        break;
    }
  }

  Future<void> _handleCheckForUpdates(BuildContext context) async {
    final updateBloc = _maybeAppUpdateBloc(context);
    if (updateBloc != null) {
      updateBloc.add(const AppUpdateManualCheckRequested());
      return;
    }
    final l10n = context.l10n;
    await showAppInfoDialog(
      context,
      title: l10n.settingsCheckForUpdates,
      message: l10n.settingsUpdateUpToDate(AccountPage.appVersion),
      icon: Icons.system_update_alt_rounded,
    );
  }

  HnGroupedRow _act(IconData i, String? a, String t, VoidCallback onTap) =>
      HnGroupedRow(icon: i, imageAsset: a, title: t, showChevron: true, onTap: onTap);

  void _openQuickMenu(BuildContext context, AuthSession session) {
    final l = context.l10n;
    showLucianAccountMenu(
      context,
      name: session.user.displayName,
      subtitle: session.tenant.name,
      items: [
        LucianAccountMenuItem(
          label: l.settingsPersonalProfile,
          icon: Icons.account_circle_outlined,
          onTap: () => context.push(AppPaths.personalProfile),
        ),
        LucianAccountMenuItem(
          label: l.passwordTitle,
          icon: Icons.key_outlined,
          onTap: () => context.push(AppPaths.changePassword),
        ),
        LucianAccountMenuItem(
          label: l.settingsSupport,
          icon: Icons.support_agent_outlined,
          onTap: () => _showSupportDialog(context, session.tenant),
        ),
        LucianAccountMenuItem(
          label: l.authLogout,
          icon: Icons.logout_rounded,
          destructive: true,
          dividerBefore: true,
          onTap: () => _confirmLogout(context),
        ),
      ],
    );
  }

  List<Widget> _securityRows(BuildContext c, UserRole role, AuthSession? session) {
    final l = c.l10n;
    HnGroupedRow nav(IconData i, String a, String t, String p) => _act(i, a, t, () => c.push(p));
    return [
      nav(Icons.account_circle_outlined, _K.moduleProfile, l.settingsPersonalProfile, AppPaths.personalProfile),
      nav(Icons.key_outlined, _K.moduleSettings, l.passwordTitle, AppPaths.changePassword),
      _act(Icons.devices_other_outlined, null, l.authLogoutAllDevices, () => _confirmLogout(c, allDevices: true)),
      nav(Icons.privacy_tip_outlined, _K.mascotSearching, l.settingsPrivacy, SettingsPaths.privacyFor(role)),
      nav(Icons.gavel_outlined, _K.stickerBook, l.settingsTerms, SettingsPaths.termsFor(role)),
      _act(
        Icons.support_agent_outlined,
        _K.moduleMessages,
        l.settingsSupport,
        () => _showSupportDialog(c, session?.tenant),
      ),
      HnGroupedRow(
        key: const ValueKey<String>('account.openDiagnostics'),
        icon: Icons.fact_check_outlined,
        title: l.diagnosticsButtonLabel,
        showChevron: true,
        onTap: () => showSafeDiagnosticsSheet(
          c,
          rawRoute: '/${role.name}/account',
          channelOverride: sl.isRegistered<AppConfig>() ? sl<AppConfig>().channel.name : 'store',
        ),
      ),
      if (!sl.isRegistered<AppConfig>() || sl<AppConfig>().enableGitHubSelfUpdate)
        _act(Icons.system_update_alt_rounded, null, l.settingsCheckForUpdates, () => _handleCheckForUpdates(c)),
    ];
  }

  Widget _buildFooter(BuildContext context, String versionText) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppKitImage(asset: _K.glassBadge, size: 42),
              const SizedBox(width: AppSpacing.sm),
              AppKitImage(asset: isDark ? _K.logoHorizontalDark : _K.glassHorizontal, height: 40),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            versionText,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupportDialog(BuildContext context, Tenant? tenant) {
    final l = context.l10n;
    final supportUrl = sl.isRegistered<AppConfig>() ? sl<AppConfig>().supportUrl?.trim() : null;
    if (supportUrl == null || supportUrl.isEmpty) {
      return showLucianDialog<void>(
        context: context,
        builder: (_) => LucianConfirmDialog(
          title: l.settingsSupport,
          subtitle: tenant != null ? l.settingsSupportSchool(tenant.name, tenant.code) : null,
          // SECURITY/HONESTY: Không bịa số điện thoại hoặc email nhà trường khi backend chưa cung cấp.
          message: l.settingsSupportMessage,
          confirmLabel: l.commonClose,
          showCancel: false,
          icon: Icons.support_agent_rounded,
        ),
      );
    }
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        icon: Icon(Icons.support_agent_rounded, color: Theme.of(dialogCtx).colorScheme.primary),
        title: Text(l.settingsSupport),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (tenant != null) ...[
              Text(
                l.settingsSupportSchool(tenant.name, tenant.code),
                style: Theme.of(dialogCtx).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(l.settingsSupportMessage, style: Theme.of(dialogCtx).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    supportUrl,
                    style: Theme.of(dialogCtx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(dialogCtx).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                LucianCopyButton(text: supportUrl),
              ],
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(l.commonClose))],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, {bool allDevices = false}) async {
    if (context.read<AuthBloc>().state.isSigningOut) return;
    final l = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: allDevices ? l.authLogoutAllDevices : l.authLogout,
      message: allDevices ? l.authLogoutAllConfirm : l.authLogoutConfirm,
      confirmLabel: allDevices ? l.authLogoutAllDevices : l.authLogout,
      destructive: true,
    );
    if (confirmed && context.mounted) context.read<AuthBloc>().add(AuthLogoutRequested(allDevices: allDevices));
  }
}
