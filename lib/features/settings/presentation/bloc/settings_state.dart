part of 'settings_bloc.dart';

final class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('vi'),
    this.hapticsEnabled = true,
  });

  factory SettingsState.fromPrefs(PreferencesStorage prefs) {
    final mode = ThemeMode.values.where((m) => m.name == prefs.themeMode).firstOrNull ?? ThemeMode.system;
    final code = prefs.localeCode;
    return SettingsState(
      themeMode: mode,
      locale: Locale(code == 'en' ? 'en' : 'vi'),
      hapticsEnabled: prefs.hapticsEnabled,
    );
  }

  final ThemeMode themeMode;
  final Locale locale;
  final bool hapticsEnabled;

  SettingsState copyWith({ThemeMode? themeMode, Locale? locale, bool? hapticsEnabled}) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    locale: locale ?? this.locale,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
  );

  @override
  List<Object?> get props => [themeMode, locale, hapticsEnabled];
}
