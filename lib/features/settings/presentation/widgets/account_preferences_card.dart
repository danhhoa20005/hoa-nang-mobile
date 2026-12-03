import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/lucian_day_night_toggle.dart';
import '../../../../core/widgets/lucian_stretchy_switch.dart';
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

    final theme = Theme.of(context);
    final isDarkEffective =
        settings.themeMode == ThemeMode.dark ||
        (settings.themeMode == ThemeMode.system && theme.brightness == Brightness.dark);
    final act = context.activityColors;
    Widget badge(IconData icon, ActivityTone tone) => ExcludeSemantics(
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: tone.foreground),
      ),
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            minTileHeight: AppSizes.minTouch + 8,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            leading: badge(Icons.palette_outlined, act.learning),
            title: Text(l10n.settingsTheme, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            subtitle: Text(themeLabel),
            trailing: LucianDayNightToggle(
              isDark: isDarkEffective,
              semanticLabel: '${l10n.settingsTheme}: $themeLabel',
              onChanged: (nextDark) {
                final nextMode = nextDark ? ThemeMode.dark : ThemeMode.light;
                final nextLabel = nextDark ? l10n.settingsThemeDark : l10n.settingsThemeLight;
                bloc.add(SettingsThemeModeChanged(nextMode));
                showLucianPopupToast(context, message: '${l10n.settingsTheme}: $nextLabel', tone: LucianToastTone.info);
              },
            ),
            onTap: () => _pickTheme(context, bloc),
          ),
          const Divider(height: 1, indent: 66),
          ListTile(
            minTileHeight: AppSizes.minTouch + 8,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            leading: badge(Icons.language_rounded, act.care),
            title: Text(
              l10n.settingsLanguage,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(langLabel),
            trailing: Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
            onTap: () => _pickLanguage(context, bloc),
          ),
          const Divider(height: 1, indent: 66),
          ListTile(
            minTileHeight: AppSizes.minTouch + 8,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            leading: badge(Icons.vibration_rounded, act.sleep),
            title: Text(l10n.settingsHaptics, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.settingsHapticsSubtitle),
            trailing: LucianStretchySwitch(
              value: settings.hapticsEnabled,
              semanticLabel: l10n.settingsHaptics,
              onChanged: (enabled) => bloc.add(SettingsHapticsToggled(enabled)),
            ),
            onTap: () => bloc.add(SettingsHapticsToggled(!settings.hapticsEnabled)),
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
                  showLucianPopupToast(
                    context,
                    message: '${l10n.settingsTheme}: ${opt.$2}',
                    tone: LucianToastTone.info,
                  );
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
                  showLucianPopupToast(
                    context,
                    message: '${l10n.settingsLanguage}: ${opt.$2}',
                    tone: LucianToastTone.info,
                  );
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
