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

/// Giao diện mở rộng cho phép đồng bộ lại bộ đệm `SharedPreferences` khi có nhiều isolate
/// (ví dụ background handler của Firebase Messaging) cùng truy cập đĩa (`OPS-04`).
abstract interface class ReloadablePreferencesStorage {
  int get schemaVersion;
  Future<void> reload();
}

extension PreferencesStorageReloadX on PreferencesStorage {
  int get schemaVersion =>
      this is ReloadablePreferencesStorage ? (this as ReloadablePreferencesStorage).schemaVersion : 0;

  Future<void> reload() =>
      this is ReloadablePreferencesStorage ? (this as ReloadablePreferencesStorage).reload() : Future.value();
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

/// Bộ di trú schema `SharedPreferences` an toàn, chạy lại nhiều lần không lỗi (idempotent) và
/// chống gián đoạn giữa chừng (`OPS-04` / `OPS-NEW-007`):
/// - Xóa từng khóa bị hỏng kiểu hoặc khóa nhạy cảm cấm lưu đĩa mà KHÔNG bao giờ `clear()` mất cài đặt hợp lệ.
/// - Chuẩn hóa các giá trị kiểu cũ (`"1"`/`"true"` -> `bool`, chuỗi số -> `int`) khi nâng cấp từ `v0.2.1..v0.2.4`.
/// - Chỉ ghi `storage.schemaVersion = 2` SAU KHI toàn bộ bước ghi và kiểm chứng đọc lại thành công.
abstract final class PreferencesMigrator {
  static const String schemaVersionKey = 'storage.schemaVersion';
  static const int targetSchemaVersion = 2;

  static const Set<String> _validThemeModes = {'system', 'light', 'dark'};
  static const Set<String> _validLocales = {'vi', 'en'};
  static const Set<String> _validTextScales = {'compact', 'normal', 'large', 'medium', 'small'};

  /// Các tiền tố/khóa nhạy cảm TUYỆT ĐỐI không được tồn tại trong `SharedPreferences`.
  static final RegExp _forbiddenSensitiveKeyPattern = RegExp(
    r'(?:^|[._-])(?:jwt|token|access_token|refresh_token|password|passwd|secret|otp|student|children|medical|allergy|bhyt|cccd|payroll|tuition)(?:$|[._-])',
    caseSensitive: false,
  );

  static int readSchemaVersion(SharedPreferences prefs) {
    final raw = prefs.get(schemaVersionKey);
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }

  static Future<void> migrate(SharedPreferences prefs, {Future<void> Function()? beforeCommitHook}) async {
    // 1. Luôn quét & loại bỏ ngay mọi khóa nhạy cảm cấm lưu đĩa (kể cả khi đã ở schema mới).
    for (final key in prefs.getKeys().toList(growable: false)) {
      if (key != SharedPreferencesStorage.schoolCodeKey && _forbiddenSensitiveKeyPattern.hasMatch(key)) {
        await prefs.remove(key);
      }
    }

    final current = readSchemaVersion(prefs);
    if (current == targetSchemaVersion && _verifyCleanTypes(prefs)) {
      return;
    }

    // 2. Di trú tên khóa legacy từ các bản phát hành đầu (v0.2.1..v0.2.3) sang khóa chuẩn mà không ghi đè khóa mới.
    await _migrateLegacyAlias(prefs, legacyKey: 'theme_mode', canonicalKey: SharedPreferencesStorage.themeKey);
    await _migrateLegacyAlias(prefs, legacyKey: 'locale_code', canonicalKey: SharedPreferencesStorage.localeKey);
    await _migrateLegacyAlias(prefs, legacyKey: 'text_scale', canonicalKey: SharedPreferencesStorage.textScaleKey);
    await _migrateLegacyAlias(
      prefs,
      legacyKey: 'last_school_code',
      canonicalKey: SharedPreferencesStorage.schoolCodeKey,
    );

    // 3. Chuẩn hóa từng khóa theo kiểu đích; khóa hỏng không thể ép kiểu chỉ bị xóa cục bộ, giữ nguyên khóa khác.
    await _normalizeAllowedString(prefs, SharedPreferencesStorage.themeKey, _validThemeModes);
    await _normalizeAllowedString(prefs, SharedPreferencesStorage.localeKey, _validLocales);
    await _normalizeAllowedString(prefs, SharedPreferencesStorage.textScaleKey, _validTextScales);
    await _normalizeTrimmedString(prefs, SharedPreferencesStorage.schoolCodeKey, maxLen: 32);
    await _normalizeTrimmedString(prefs, SharedPreferencesStorage.dismissedUpdateKey, maxLen: 32);
    await _normalizeBool(prefs, SharedPreferencesStorage.hapticsKey);
    await _normalizeBool(prefs, SharedPreferencesStorage.onboardingSeenKey);
    await _normalizeBool(prefs, SharedPreferencesStorage.pushMasterKey);
    await _normalizeBool(prefs, SharedPreferencesStorage.pushChatKey);
    await _normalizeBool(prefs, SharedPreferencesStorage.pushSchoolKey);
    await _normalizeBool(prefs, SharedPreferencesStorage.pushPromptDismissedKey);
    await _normalizeInt(prefs, SharedPreferencesStorage.lastUpdateAutoCheckKey);

    if (beforeCommitHook != null) {
      await beforeCommitHook();
    }

    // 4. Xác minh toàn bộ kiểu dữ liệu hợp lệ trước khi đóng dấu hoàn thành migration.
    if (!_verifyCleanTypes(prefs)) {
      throw StateError('PreferencesMigrator verification failed prior to schema commit');
    }
    final ok = await prefs.setInt(schemaVersionKey, targetSchemaVersion);
    if (!ok || readSchemaVersion(prefs) != targetSchemaVersion) {
      throw StateError('PreferencesMigrator failed to persist schemaVersion=$targetSchemaVersion');
    }
  }

  static Future<void> _migrateLegacyAlias(
    SharedPreferences prefs, {
    required String legacyKey,
    required String canonicalKey,
  }) async {
    if (!prefs.containsKey(legacyKey)) return;
    final legacyVal = prefs.get(legacyKey);
    if (!prefs.containsKey(canonicalKey) && legacyVal is String && legacyVal.trim().isNotEmpty) {
      await prefs.setString(canonicalKey, legacyVal.trim());
    }
    await prefs.remove(legacyKey);
  }

  static Future<void> _normalizeAllowedString(SharedPreferences prefs, String key, Set<String> allowed) async {
    if (!prefs.containsKey(key)) return;
    final raw = prefs.get(key);
    if (raw is String) {
      final norm = raw.trim().toLowerCase();
      if (allowed.contains(norm)) {
        if (norm != raw) await prefs.setString(key, norm);
        return;
      }
    }
    await prefs.remove(key);
  }

  static Future<void> _normalizeTrimmedString(SharedPreferences prefs, String key, {required int maxLen}) async {
    if (!prefs.containsKey(key)) return;
    final raw = prefs.get(key);
    if (raw is String) {
      final norm = raw.trim();
      if (norm.isNotEmpty && norm.length <= maxLen) {
        if (norm != raw) await prefs.setString(key, norm);
        return;
      }
    }
    await prefs.remove(key);
  }

  static Future<void> _normalizeBool(SharedPreferences prefs, String key) async {
    if (!prefs.containsKey(key)) return;
    final raw = prefs.get(key);
    if (raw is bool) return;
    final coerced = SharedPreferencesStorage.coerceBool(raw);
    if (coerced != null) {
      await prefs.setBool(key, coerced);
    } else {
      await prefs.remove(key);
    }
  }

  static Future<void> _normalizeInt(SharedPreferences prefs, String key) async {
    if (!prefs.containsKey(key)) return;
    final raw = prefs.get(key);
    if (raw is int && raw >= 0) return;
    final coerced = SharedPreferencesStorage.coerceNonNegativeInt(raw);
    if (coerced != null) {
      await prefs.setInt(key, coerced);
    } else {
      await prefs.remove(key);
    }
  }

  static bool _verifyCleanTypes(SharedPreferences prefs) {
    const stringKeys = [
      SharedPreferencesStorage.themeKey,
      SharedPreferencesStorage.localeKey,
      SharedPreferencesStorage.textScaleKey,
      SharedPreferencesStorage.schoolCodeKey,
      SharedPreferencesStorage.dismissedUpdateKey,
    ];
    const boolKeys = [
      SharedPreferencesStorage.hapticsKey,
      SharedPreferencesStorage.onboardingSeenKey,
      SharedPreferencesStorage.pushMasterKey,
      SharedPreferencesStorage.pushChatKey,
      SharedPreferencesStorage.pushSchoolKey,
      SharedPreferencesStorage.pushPromptDismissedKey,
    ];
    for (final k in stringKeys) {
      final v = prefs.get(k);
      if (v != null && v is! String) return false;
    }
    for (final k in boolKeys) {
      final v = prefs.get(k);
      if (v != null && v is! bool) return false;
    }
    final ms = prefs.get(SharedPreferencesStorage.lastUpdateAutoCheckKey);
    if (ms != null && ms is! int) return false;
    return true;
  }
}

class SharedPreferencesStorage
    implements PreferencesStorage, AppUpdatePreferences, PushNotificationPreferences, ReloadablePreferencesStorage {
  SharedPreferencesStorage(this._prefs);

  /// Khởi tạo kèm chạy di trú schema an toàn trước khi cung cấp cho DI (`OPS-04`).
  static Future<SharedPreferencesStorage> open(
    SharedPreferences prefs, {
    Future<void> Function()? beforeCommitHook,
  }) async {
    await PreferencesMigrator.migrate(prefs, beforeCommitHook: beforeCommitHook);
    return SharedPreferencesStorage(prefs);
  }

  final SharedPreferences _prefs;

  static const String themeKey = 'settings.themeMode';
  static const String localeKey = 'settings.locale';
  static const String textScaleKey = 'settings.textScale';
  static const String hapticsKey = 'settings.haptics';
  static const String schoolCodeKey = 'auth.lastSchoolCode';
  static const String onboardingSeenKey = 'app.onboardingSeen';
  static const String dismissedUpdateKey = 'app_update.dismissedVersion';
  static const String lastUpdateAutoCheckKey = 'app_update.lastAutoCheckMs';
  static const String pushMasterKey = 'push.enabled';
  static const String pushChatKey = 'push.chatEnabled';
  static const String pushSchoolKey = 'push.schoolEnabled';
  static const String pushPromptDismissedKey = 'push.promptDismissed';

  static bool? coerceBool(Object? raw) {
    if (raw is bool) return raw;
    if (raw is int) return raw == 1 ? true : (raw == 0 ? false : null);
    if (raw is String) {
      return switch (raw.trim().toLowerCase()) {
        'true' || '1' || 'yes' => true,
        'false' || '0' || 'no' => false,
        _ => null,
      };
    }
    return null;
  }

  static int? coerceNonNegativeInt(Object? raw) {
    if (raw is int) return raw >= 0 ? raw : null;
    if (raw is String) {
      final parsed = int.tryParse(raw.trim());
      return (parsed != null && parsed >= 0) ? parsed : null;
    }
    return null;
  }

  String? _safeString(String key) {
    final raw = _prefs.get(key);
    return raw is String ? raw : null;
  }

  bool _safeBool(String key, {required bool fallback}) => coerceBool(_prefs.get(key)) ?? fallback;

  @override
  int get schemaVersion => PreferencesMigrator.readSchemaVersion(_prefs);

  @override
  Future<void> reload() => _prefs.reload();

  @override
  String? get themeMode => _safeString(themeKey);
  @override
  String? get localeCode => _safeString(localeKey);
  @override
  String? get textScale => _safeString(textScaleKey);
  @override
  bool get hapticsEnabled => _safeBool(hapticsKey, fallback: true);
  @override
  String? get lastSchoolCode => _safeString(schoolCodeKey);
  @override
  bool get onboardingSeen => _safeBool(onboardingSeenKey, fallback: false);
  @override
  String? get dismissedUpdateVersion => _safeString(dismissedUpdateKey);
  @override
  int? get lastUpdateAutoCheckMs => coerceNonNegativeInt(_prefs.get(lastUpdateAutoCheckKey));
  @override
  bool get pushNotificationsEnabled => _safeBool(pushMasterKey, fallback: true);
  @override
  bool get chatPushEnabled => _safeBool(pushChatKey, fallback: true);
  @override
  bool get schoolPushEnabled => _safeBool(pushSchoolKey, fallback: true);
  @override
  bool get pushPromptDismissed => _safeBool(pushPromptDismissedKey, fallback: false);

  @override
  Future<void> setThemeMode(String value) => _prefs.setString(themeKey, value);
  @override
  Future<void> setLocaleCode(String value) => _prefs.setString(localeKey, value);
  @override
  Future<void> setTextScale(String value) => _prefs.setString(textScaleKey, value);
  @override
  Future<void> setHapticsEnabled(bool value) => _prefs.setBool(hapticsKey, value);
  @override
  Future<void> setOnboardingSeen(bool value) => _prefs.setBool(onboardingSeenKey, value);
  @override
  Future<void> setLastSchoolCode(String? value) async {
    if (value == null || value.trim().isEmpty) {
      await _prefs.remove(schoolCodeKey);
    } else {
      await _prefs.setString(schoolCodeKey, value.trim());
    }
  }

  @override
  Future<void> setDismissedUpdateVersion(String? value) async {
    if (value == null || value.trim().isEmpty) {
      await _prefs.remove(dismissedUpdateKey);
    } else {
      await _prefs.setString(dismissedUpdateKey, value.trim());
    }
  }

  @override
  Future<void> setLastUpdateAutoCheckMs(int value) => _prefs.setInt(lastUpdateAutoCheckKey, value);
  @override
  Future<void> setPushNotificationsEnabled(bool value) => _prefs.setBool(pushMasterKey, value);
  @override
  Future<void> setChatPushEnabled(bool value) => _prefs.setBool(pushChatKey, value);
  @override
  Future<void> setSchoolPushEnabled(bool value) => _prefs.setBool(pushSchoolKey, value);
  @override
  Future<void> setPushPromptDismissed(bool value) => _prefs.setBool(pushPromptDismissedKey, value);
}
