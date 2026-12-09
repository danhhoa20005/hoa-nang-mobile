import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_locale.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/theme/app_text_scale.dart';
import '../../../../core/utils/app_haptics.dart';

part 'settings_event.dart';
part 'settings_state.dart';

/// Cài đặt giao diện cục bộ (không nhạy cảm): theme, cỡ chữ, ngôn ngữ, haptic.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._prefs) : super(SettingsState.fromPrefs(_prefs)) {
    AppHaptics.enabled = state.hapticsEnabled;
    AppLocale.setLanguageCode(state.locale.languageCode);
    on<SettingsThemeModeChanged>(_onTheme, transformer: sequential());
    on<SettingsLocaleChanged>(_onLocale, transformer: sequential());
    on<SettingsTextScaleChanged>(_onTextScale, transformer: sequential());
    on<SettingsHapticsToggled>(_onHaptics, transformer: sequential());
  }

  final PreferencesStorage _prefs;

  Future<void> _onTheme(SettingsThemeModeChanged event, Emitter<SettingsState> emit) async {
    if (state.themeMode != ThemeMode.light) {
      emit(state.copyWith(themeMode: ThemeMode.light));
    }
    await _persist(() => _prefs.setThemeMode(ThemeMode.light.name), 'themeMode');
  }

  Future<void> _onLocale(SettingsLocaleChanged event, Emitter<SettingsState> emit) async {
    AppLocale.setLanguageCode(event.languageCode);
    emit(state.copyWith(locale: Locale(event.languageCode)));
    await _persist(() => _prefs.setLocaleCode(event.languageCode), 'locale');
  }

  Future<void> _onTextScale(SettingsTextScaleChanged event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(textScale: event.textScale));
    await _persist(() => _prefs.setTextScale(event.textScale.storageCode), 'textScale');
  }

  Future<void> _onHaptics(SettingsHapticsToggled event, Emitter<SettingsState> emit) async {
    AppHaptics.enabled = event.enabled;
    emit(state.copyWith(hapticsEnabled: event.enabled));
    await _persist(() => _prefs.setHapticsEnabled(event.enabled), 'haptics');
  }

  Future<void> _persist(Future<void> Function() write, String key) async {
    try {
      await write();
    } catch (e, st) {
      RedactedLogger.log('Failed to persist preference: $key', name: 'settings', error: e, stackTrace: st);
    }
  }
}
