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
  String? get skippedUpdateVersion;
  int? get lastUpdateCheckEpochMs;
  Future<void> setThemeMode(String value);
  Future<void> setLocaleCode(String value);
  Future<void> setHapticsEnabled(bool value);
  Future<void> setLastSchoolCode(String? value);
  Future<void> setSkippedUpdateVersion(String? value);
  Future<void> setLastUpdateCheckEpochMs(int epochMs);
}

class SharedPreferencesStorage implements PreferencesStorage {
  SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _theme = 'settings.themeMode';
  static const _locale = 'settings.locale';
  static const _haptics = 'settings.haptics';
  static const _schoolCode = 'auth.lastSchoolCode';
  static const _skippedUpdate = 'app_update.skippedVersion';
  static const _lastUpdateCheck = 'app_update.lastCheckEpochMs';

  @override
  String? get themeMode => _prefs.getString(_theme);
  @override
  String? get localeCode => _prefs.getString(_locale);
  @override
  bool get hapticsEnabled => _prefs.getBool(_haptics) ?? true;
  @override
  String? get lastSchoolCode => _prefs.getString(_schoolCode);
  @override
  String? get skippedUpdateVersion => _prefs.getString(_skippedUpdate);
  @override
  int? get lastUpdateCheckEpochMs => _prefs.getInt(_lastUpdateCheck);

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

  @override
  Future<void> setSkippedUpdateVersion(String? value) async {
    if (value == null || value.isEmpty) {
      await _prefs.remove(_skippedUpdate);
    } else {
      await _prefs.setString(_skippedUpdate, value);
    }
  }

  @override
  Future<void> setLastUpdateCheckEpochMs(int epochMs) => _prefs.setInt(_lastUpdateCheck, epochMs);
}
