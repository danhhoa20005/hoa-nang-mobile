import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_locale.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/utils/app_haptics.dart';

part 'settings_event.dart';
part 'settings_state.dart';

/// Cài đặt giao diện cục bộ (không nhạy cảm): theme, ngôn ngữ, haptic.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._prefs) : super(SettingsState.fromPrefs(_prefs)) {
    AppHaptics.enabled = state.hapticsEnabled;
    AppLocale.setLanguageCode(state.locale.languageCode);
    on<SettingsThemeModeChanged>(_onTheme, transformer: sequential());
    on<SettingsLocaleChanged>(_onLocale, transformer: sequential());
    on<SettingsHapticsToggled>(_onHaptics, transformer: sequential());
  }

  final PreferencesStorage _prefs;

  Future<void> _onTheme(SettingsThemeModeChanged event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(themeMode: event.mode));
    await _prefs.setThemeMode(event.mode.name);
  }

  Future<void> _onLocale(SettingsLocaleChanged event, Emitter<SettingsState> emit) async {
    AppLocale.setLanguageCode(event.languageCode);
    emit(state.copyWith(locale: Locale(event.languageCode)));
    await _prefs.setLocaleCode(event.languageCode);
  }

  Future<void> _onHaptics(SettingsHapticsToggled event, Emitter<SettingsState> emit) async {
    AppHaptics.enabled = event.enabled;
    emit(state.copyWith(hapticsEnabled: event.enabled));
    await _prefs.setHapticsEnabled(event.enabled);
  }
}
