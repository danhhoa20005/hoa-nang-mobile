import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Hợp đồng lưu trữ bền vững tùy chọn Giao diện Sáng/Tối và Cỡ chữ trợ năng.
abstract interface class ThemeStorage {
  Future<ThemeMode> readThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
  Future<bool> readLargeTextEnabled();
  Future<void> saveLargeTextEnabled({required bool enabled});
}

/// Triển khai [ThemeStorage] dựa trên [FlutterSecureStorage] có cơ chế an toàn
/// tự động bỏ qua lỗi kênh nền tảng khi chạy trong môi trường kiểm thử tự động.
class SecureThemeStorage implements ThemeStorage {
  const SecureThemeStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _themeModeKey = 'hoa_nang_theme_mode';
  static const String _largeTextKey = 'hoa_nang_large_text_enabled';

  @override
  Future<ThemeMode> readThemeMode() async {
    try {
      final raw = await _storage.read(key: _themeModeKey);
      return switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      await _storage.write(key: _themeModeKey, value: mode.name);
    } catch (_) {}
  }

  @override
  Future<bool> readLargeTextEnabled() async {
    try {
      final raw = await _storage.read(key: _largeTextKey);
      return raw == 'true';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> saveLargeTextEnabled({required bool enabled}) async {
    try {
      await _storage.write(key: _largeTextKey, value: enabled.toString());
    } catch (_) {}
  }
}
