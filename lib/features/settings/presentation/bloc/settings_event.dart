part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

final class SettingsThemeModeChanged extends SettingsEvent {
  const SettingsThemeModeChanged(this.mode);

  final ThemeMode mode;

  @override
  List<Object?> get props => [mode];
}

final class SettingsLocaleChanged extends SettingsEvent {
  const SettingsLocaleChanged(this.languageCode);

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

final class SettingsTextScaleChanged extends SettingsEvent {
  const SettingsTextScaleChanged(this.textScale);

  final AppTextScale textScale;

  @override
  List<Object?> get props => [textScale];
}

final class SettingsHapticsToggled extends SettingsEvent {
  const SettingsHapticsToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
