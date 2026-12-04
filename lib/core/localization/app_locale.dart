import 'package:intl/intl.dart';

/// Quản lý mã ngôn ngữ đang hoạt động cho toàn ứng dụng (thuần Dart, không phụ thuộc Flutter).
///
/// NOTE: Đồng bộ từ `SettingsBloc` và `SchoolApp` để các tầng thuần Dart
/// (`Formatters`, `PreschoolEnums`, `PureL10n`, domain/data/BLoC, header `Accept-Language`)
/// phản hồi tức thì khi người dùng chuyển đổi Tiếng Việt / English.
abstract final class AppLocale {
  static String _languageCode = 'vi';

  /// Mã ngôn ngữ hiện tại (`'vi'` hoặc `'en'`).
  static String get languageCode => _languageCode;

  /// Có đang bật Tiếng Anh hay không.
  static bool get isEnglish => _languageCode == 'en';

  /// Có đang bật Tiếng Việt hay không.
  static bool get isVietnamese => _languageCode == 'vi';

  /// Cập nhật mã ngôn ngữ hiện tại và đồng bộ `Intl.defaultLocale`.
  static void setLanguageCode(String code) {
    final normalized = code.toLowerCase().startsWith('en') ? 'en' : 'vi';
    _languageCode = normalized;
    Intl.defaultLocale = normalized;
  }

  /// Ưu tiên thông điệp server khi đang ở Tiếng Việt; ở Tiếng Anh luôn dùng
  /// bản dịch [fallback] để tránh rò rỉ thông báo tiếng Việt từ backend.
  static String serverMessageOr(String? serverMessage, String fallback, {String? locale}) {
    final isEn = (locale ?? _languageCode).toLowerCase().startsWith('en');
    final trimmed = serverMessage?.trim();
    if (!isEn && trimmed != null && trimmed.isNotEmpty) return trimmed;
    return fallback;
  }
}
