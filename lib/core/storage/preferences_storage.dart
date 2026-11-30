import 'package:shared_preferences/shared_preferences.dart';

/// Cài đặt KHÔNG nhạy cảm của người dùng (giao diện, ngôn ngữ, haptic,
/// mã trường gần nhất).
///
/// SECURITY: Không lưu token, mật khẩu hay dữ liệu trẻ em ở đây.
abstract interface class PreferencesStorage {
  String? get themeMode;
  String? get localeCode;
  bool get hapticsEnabled;
  String? get lastSchoolCode;
  Future<void> setThemeMode(String value);
  Future<void> setLocaleCode(String value);
  Future<void> setHapticsEnabled(bool value);
  Future<void> setLastSchoolCode(String? value);
}

class SharedPreferencesStorage implements PreferencesStorage {
  SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _theme = 'settings.themeMode';
  static const _locale = 'settings.locale';
  static const _haptics = 'settings.haptics';
  static const _schoolCode = 'auth.lastSchoolCode';

  @override
  String? get themeMode => _prefs.getString(_theme);
  @override
  String? get localeCode => _prefs.getString(_locale);
  @override
  bool get hapticsEnabled => _prefs.getBool(_haptics) ?? true;
  @override
  String? get lastSchoolCode => _prefs.getString(_schoolCode);

  @override
  Future<void> setThemeMode(String value) => _prefs.setString(_theme, value);
  @override
  Future<void> setLocaleCode(String value) => _prefs.setString(_locale, value);
  @override
  Future<void> setHapticsEnabled(bool value) => _prefs.setBool(_haptics, value);
  @override
  Future<void> setLastSchoolCode(String? value) async {
    if (value == null || value.isEmpty) {
      await _prefs.remove(_schoolCode);
    } else {
      await _prefs.setString(_schoolCode, value);
    }
  }
}
