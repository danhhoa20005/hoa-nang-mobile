import 'package:shared_preferences/shared_preferences.dart';

/// Cài đặt KHÔNG nhạy cảm của người dùng (giao diện, ngôn ngữ, haptic,
/// mã trường gần nhất).
///
/// SECURITY: Không lưu token, mật khẩu hay dữ liệu trẻ em ở đây.
abstract interface class PreferencesStorage {
  String? get themeMode;
  String? get localeCode;
  String? get textScale;
  bool get hapticsEnabled;
  String? get lastSchoolCode;
  bool get onboardingSeen;
  Future<void> setThemeMode(String value);
  Future<void> setLocaleCode(String value);
  Future<void> setTextScale(String value);
  Future<void> setHapticsEnabled(bool value);
  Future<void> setLastSchoolCode(String? value);
  Future<void> setOnboardingSeen(bool value);
}

/// Giao diện mở rộng lưu trạng thái kiểm tra phiên bản ứng dụng (không nhạy cảm).
///
/// NOTE: Tách sub-interface + extension fallback để giữ tương thích 100% với các
/// test double triển khai trực tiếp [PreferencesStorage].
abstract interface class AppUpdatePreferences {
  String? get dismissedUpdateVersion;
  int? get lastUpdateAutoCheckMs;
  Future<void> setDismissedUpdateVersion(String? value);
  Future<void> setLastUpdateAutoCheckMs(int value);
}

extension PreferencesStorageAppUpdateX on PreferencesStorage {
  String? get dismissedUpdateVersion =>
      this is AppUpdatePreferences ? (this as AppUpdatePreferences).dismissedUpdateVersion : null;

  DateTime? get lastUpdateAutoCheckAt {
    final ms = this is AppUpdatePreferences ? (this as AppUpdatePreferences).lastUpdateAutoCheckMs : null;
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  Future<void> setDismissedUpdateVersion(String? value) =>
      this is AppUpdatePreferences ? (this as AppUpdatePreferences).setDismissedUpdateVersion(value) : Future.value();

  Future<void> setLastUpdateAutoCheckAt(DateTime value) => this is AppUpdatePreferences
      ? (this as AppUpdatePreferences).setLastUpdateAutoCheckMs(value.toUtc().millisecondsSinceEpoch)
      : Future.value();
}

/// Giao diện mở rộng lưu tùy chọn bật/tắt thông báo đẩy ngoài màn hình (không nhạy cảm).
abstract interface class PushNotificationPreferences {
  bool get pushNotificationsEnabled;
  bool get chatPushEnabled;
  bool get schoolPushEnabled;
  bool get pushPromptDismissed;
  Future<void> setPushNotificationsEnabled(bool value);
  Future<void> setChatPushEnabled(bool value);
  Future<void> setSchoolPushEnabled(bool value);
  Future<void> setPushPromptDismissed(bool value);
}

extension PreferencesStoragePushX on PreferencesStorage {
  bool get pushNotificationsEnabled =>
      this is PushNotificationPreferences ? (this as PushNotificationPreferences).pushNotificationsEnabled : true;

  bool get chatPushEnabled =>
      this is PushNotificationPreferences ? (this as PushNotificationPreferences).chatPushEnabled : true;

  bool get schoolPushEnabled =>
      this is PushNotificationPreferences ? (this as PushNotificationPreferences).schoolPushEnabled : true;

  bool get pushPromptDismissed =>
      this is PushNotificationPreferences ? (this as PushNotificationPreferences).pushPromptDismissed : false;

  Future<void> setPushNotificationsEnabled(bool value) => this is PushNotificationPreferences
      ? (this as PushNotificationPreferences).setPushNotificationsEnabled(value)
      : Future.value();

  Future<void> setChatPushEnabled(bool value) => this is PushNotificationPreferences
      ? (this as PushNotificationPreferences).setChatPushEnabled(value)
      : Future.value();

  Future<void> setSchoolPushEnabled(bool value) => this is PushNotificationPreferences
      ? (this as PushNotificationPreferences).setSchoolPushEnabled(value)
      : Future.value();

  Future<void> setPushPromptDismissed(bool value) => this is PushNotificationPreferences
      ? (this as PushNotificationPreferences).setPushPromptDismissed(value)
      : Future.value();
}

class SharedPreferencesStorage implements PreferencesStorage, AppUpdatePreferences, PushNotificationPreferences {
  SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _theme = 'settings.themeMode';
  static const _locale = 'settings.locale';
  static const _textScale = 'settings.textScale';
  static const _haptics = 'settings.haptics';
  static const _schoolCode = 'auth.lastSchoolCode';
  static const _onboardingSeen = 'app.onboardingSeen';
  static const _dismissedUpdateVersion = 'app_update.dismissedVersion';
  static const _lastUpdateAutoCheckMs = 'app_update.lastAutoCheckMs';
  static const _pushMaster = 'push.enabled';
  static const _pushChat = 'push.chatEnabled';
  static const _pushSchool = 'push.schoolEnabled';
  static const _pushPromptDismissed = 'push.promptDismissed';

  @override
  String? get themeMode => _prefs.getString(_theme);
  @override
  String? get localeCode => _prefs.getString(_locale);
  @override
  String? get textScale => _prefs.getString(_textScale);
  @override
  bool get hapticsEnabled => _prefs.getBool(_haptics) ?? true;
  @override
  String? get lastSchoolCode => _prefs.getString(_schoolCode);
  @override
  bool get onboardingSeen => _prefs.getBool(_onboardingSeen) ?? false;
  @override
  String? get dismissedUpdateVersion => _prefs.getString(_dismissedUpdateVersion);
  @override
  int? get lastUpdateAutoCheckMs => _prefs.getInt(_lastUpdateAutoCheckMs);
  @override
  bool get pushNotificationsEnabled => _prefs.getBool(_pushMaster) ?? true;
  @override
  bool get chatPushEnabled => _prefs.getBool(_pushChat) ?? true;
  @override
  bool get schoolPushEnabled => _prefs.getBool(_pushSchool) ?? true;
  @override
  bool get pushPromptDismissed => _prefs.getBool(_pushPromptDismissed) ?? false;

  @override
  Future<void> setThemeMode(String value) => _prefs.setString(_theme, value);
  @override
  Future<void> setLocaleCode(String value) => _prefs.setString(_locale, value);
  @override
  Future<void> setTextScale(String value) => _prefs.setString(_textScale, value);
  @override
  Future<void> setHapticsEnabled(bool value) => _prefs.setBool(_haptics, value);
  @override
  Future<void> setOnboardingSeen(bool value) => _prefs.setBool(_onboardingSeen, value);
  @override
  Future<void> setLastSchoolCode(String? value) async {
    if (value == null || value.isEmpty) {
      await _prefs.remove(_schoolCode);
    } else {
      await _prefs.setString(_schoolCode, value);
    }
  }

  @override
  Future<void> setDismissedUpdateVersion(String? value) async {
    if (value == null || value.isEmpty) {
      await _prefs.remove(_dismissedUpdateVersion);
    } else {
      await _prefs.setString(_dismissedUpdateVersion, value);
    }
  }

  @override
  Future<void> setLastUpdateAutoCheckMs(int value) => _prefs.setInt(_lastUpdateAutoCheckMs, value);
  @override
  Future<void> setPushNotificationsEnabled(bool value) => _prefs.setBool(_pushMaster, value);
  @override
  Future<void> setChatPushEnabled(bool value) => _prefs.setBool(_pushChat, value);
  @override
  Future<void> setSchoolPushEnabled(bool value) => _prefs.setBool(_pushSchool, value);
  @override
  Future<void> setPushPromptDismissed(bool value) => _prefs.setBool(_pushPromptDismissed, value);
}
