import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/storage/theme_storage.dart';
import 'theme_event.dart';
import 'theme_state.dart';

/// Khối quản lý trạng thái giao diện Sáng/Tối và cỡ chữ trợ năng toàn cục (`Full Bloc<ThemeEvent, ThemeState>`).
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc({ThemeStorage? storage})
    : _storage = storage ?? const SecureThemeStorage(),
      super(const ThemeState()) {
    on<ThemePreferencesRestoreRequested>(_onRestoreRequested);
    on<ThemeModeChanged>(_onThemeModeChanged);
    on<LargeTextToggled>(_onLargeTextToggled);
  }

  final ThemeStorage _storage;

  /// Xử lý [ThemePreferencesRestoreRequested]: đọc tùy chọn giao diện và cỡ chữ đã lưu.
  Future<void> _onRestoreRequested(
    ThemePreferencesRestoreRequested event,
    Emitter<ThemeState> emit,
  ) async {
    final savedMode = await _storage.readThemeMode();
    final savedLargeText = await _storage.readLargeTextEnabled();
    if (emit.isDone) return;
    emit(
      state.copyWith(themeMode: savedMode, largeTextEnabled: savedLargeText),
    );
  }

  /// Xử lý [ThemeModeChanged]: cập nhật `themeMode` mới và lưu bền vững vào `ThemeStorage`.
  Future<void> _onThemeModeChanged(
    ThemeModeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    if (state.themeMode == event.themeMode) return;
    emit(state.copyWith(themeMode: event.themeMode));
    await _storage.saveThemeMode(event.themeMode);
  }

  /// Xử lý [LargeTextToggled]: bật hoặc tắt chế độ chữ lớn `1.12x` và lưu vào `ThemeStorage`.
  Future<void> _onLargeTextToggled(
    LargeTextToggled event,
    Emitter<ThemeState> emit,
  ) async {
    if (state.largeTextEnabled == event.enabled) return;
    emit(state.copyWith(largeTextEnabled: event.enabled));
    await _storage.saveLargeTextEnabled(enabled: event.enabled);
  }
}
