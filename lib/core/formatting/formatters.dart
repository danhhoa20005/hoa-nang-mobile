import 'package:intl/intl.dart';

import '../localization/app_locale.dart';

/// Định dạng ngày giờ theo múi giờ trường (mặc định Asia/Ho_Chi_Minh, UTC+7).
///
/// NOTE: Việt Nam không có giờ mùa hè nên dùng offset cố định +7 là chính xác.
/// Không lấy ngày nghiệp vụ bằng `toIso8601String().substring(0, 10)` trên giờ
/// UTC vì sẽ lệch ngày trước 7h sáng.
abstract final class SchoolTime {
  static const Duration offset = Duration(hours: 7);

  /// Thời điểm hiện tại quy về giờ trường (DateTime "naive" mang giá trị giờ VN).
  static DateTime now([DateTime? clock]) => toSchool(clock ?? DateTime.now());

  static DateTime toSchool(DateTime instant) {
    final utc = instant.toUtc().add(offset);
    return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute, utc.second);
  }

  /// Ngày nghiệp vụ `yyyy-MM-dd` theo giờ trường.
  static String dateKey(DateTime date) {
    final d = date.isUtc ? toSchool(date) : date;
    return _key.format(DateTime(d.year, d.month, d.day));
  }

  static String todayKey([DateTime? clock]) => dateKey(now(clock));

  /// Parse `yyyy-MM-dd` thành DateTime (ngày, không giờ).
  static DateTime? parseDateKey(String? key) {
    if (key == null || key.length < 10) return null;
    return DateTime.tryParse(key.substring(0, 10));
  }

  static final DateFormat _key = DateFormat('yyyy-MM-dd');
}

/// Hiển thị ngày/giờ/tiền cho người dùng.
abstract final class Formatters {
  static String date(DateTime? value, [String? locale]) {
    if (value == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    final d = value.isUtc ? SchoolTime.toSchool(value) : value;
    return DateFormat('dd/MM/yyyy', loc).format(d);
  }

  static String time(DateTime? value, [String? locale]) {
    if (value == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    return DateFormat('HH:mm', loc).format(SchoolTime.toSchool(value));
  }

  static String dateTime(DateTime? value, [String? locale]) {
    if (value == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    return DateFormat('HH:mm dd/MM/yyyy', loc).format(SchoolTime.toSchool(value));
  }

  static String weekdayDate(DateTime value, [String? locale]) {
    final loc = locale ?? AppLocale.languageCode;
    final d = value.isUtc ? SchoolTime.toSchool(value) : value;
    return DateFormat('EEEE, dd/MM', loc).format(d);
  }

  /// Hiển thị chuỗi ngày `yyyy-MM-dd` (hoặc ISO) sang `dd/MM/yyyy` thống nhất.
  static String dateKeyDisplay(String? key, [String? locale]) {
    if (key == null || key.trim().isEmpty) return '—';
    final parsed = SchoolTime.parseDateKey(key.trim());
    if (parsed == null) return key;
    final loc = locale ?? AppLocale.languageCode;
    return DateFormat('dd/MM/yyyy', loc).format(parsed);
  }

  /// Định dạng kỳ `YYYY-MM` thành `MM/YYYY` (trả nguyên bản nếu không khớp).
  static String period(String? periodKey) {
    if (periodKey == null || periodKey.trim().isEmpty) return '—';
    final parts = periodKey.trim().split('-');
    if (parts.length == 2 && parts[0].length == 4 && parts[1].length == 2) {
      return '${parts[1]}/${parts[0]}';
    }
    return periodKey;
  }

  /// Tiền VND số nguyên, ví dụ `4.300.000 ₫`.
  static String money(int? amount, [String? locale]) {
    if (amount == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    return NumberFormat.currency(
      locale: loc.startsWith('vi') ? 'vi_VN' : 'en_US',
      symbol: '₫',
      decimalDigits: 0,
    ).format(amount);
  }

  /// Ký tự viết tắt cho avatar (không dùng ảnh thật trong mock).
  static String initials(String name) {
    final parts = name
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty && p.toLowerCase() != 'bé' && p.toLowerCase() != 'cô')
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters(1).toUpperCase();
    return (parts[parts.length - 2].characters(1) + parts.last.characters(1)).toUpperCase();
  }
}

extension on String {
  String characters(int count) => runes.take(count).map(String.fromCharCode).join();
}
