import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../bloc/settings_bloc.dart';

/// Khối cài đặt giao diện, ngôn ngữ và rung phản hồi trên màn hình Tài khoản.
class AccountPreferencesCard extends StatelessWidget {
  const AccountPreferencesCard({super.key, required this.settings});

  final SettingsState settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SettingsBloc>();
    final themeLabel = switch (settings.themeMode) {
      ThemeMode.light => l10n.settingsThemeLight,
      ThemeMode.dark => l10n.settingsThemeDark,
      ThemeMode.system => l10n.settingsThemeSystem,
    };
    final langLabel = settings.locale.languageCode == 'en' ? l10n.settingsLanguageEn : l10n.settingsLanguageVi;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            minTileHeight: AppSizes.minTouch + 4,
            leading: Icon(Icons.palette_outlined, color: Theme.of(context).colorScheme.primary),
            title: Text(l10n.settingsTheme),
            subtitle: Text(themeLabel),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickTheme(context, bloc),
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            minTileHeight: AppSizes.minTouch + 4,
            leading: Icon(Icons.language_rounded, color: Theme.of(context).colorScheme.primary),
            title: Text(l10n.settingsLanguage),
            subtitle: Text(langLabel),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickLanguage(context, bloc),
          ),
          const Divider(height: 1, indent: 56),
          SwitchListTile(
            secondary: Icon(Icons.vibration_rounded, color: Theme.of(context).colorScheme.primary),
            title: Text(l10n.settingsHaptics),
            subtitle: Text(l10n.settingsHapticsSubtitle),
            value: settings.hapticsEnabled,
            onChanged: (enabled) => bloc.add(SettingsHapticsToggled(enabled)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTheme(BuildContext context, SettingsBloc bloc) {
    final l10n = context.l10n;
    final options = [
      (ThemeMode.system, l10n.settingsThemeSystem, Icons.brightness_auto_outlined),
      (ThemeMode.light, l10n.settingsThemeLight, Icons.light_mode_outlined),
      (ThemeMode.dark, l10n.settingsThemeDark, Icons.dark_mode_outlined),
    ];
    return showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Text(l10n.settingsTheme, style: Theme.of(sheetCtx).textTheme.titleMedium),
            ),
            for (final opt in options)
              ListTile(
                minTileHeight: AppSizes.minTouch + 4,
                leading: Icon(opt.$3),
                title: Text(opt.$2),
                trailing: settings.themeMode == opt.$1 ? const Icon(Icons.check_circle_rounded) : null,
                selected: settings.themeMode == opt.$1,
                onTap: () {
                  bloc.add(SettingsThemeModeChanged(opt.$1));
                  Navigator.of(sheetCtx).pop();
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, SettingsBloc bloc) {
    final l10n = context.l10n;
    final options = [('vi', l10n.settingsLanguageVi), ('en', l10n.settingsLanguageEn)];
    return showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Text(l10n.settingsLanguage, style: Theme.of(sheetCtx).textTheme.titleMedium),
            ),
            for (final opt in options)
              ListTile(
                minTileHeight: AppSizes.minTouch + 4,
                leading: const Icon(Icons.translate_rounded),
                title: Text(opt.$2),
                trailing: settings.locale.languageCode == opt.$1 ? const Icon(Icons.check_circle_rounded) : null,
                selected: settings.locale.languageCode == opt.$1,
                onTap: () {
                  bloc.add(SettingsLocaleChanged(opt.$1));
                  Navigator.of(sheetCtx).pop();
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
