/// Tiện ích xử lý ngày/giờ theo chuẩn múi giờ nhà trường (`Asia/Ho_Chi_Minh`, UTC+7).
///
/// Đảm bảo ngày làm việc (`YYYY-MM-DD`) gửi lên API khớp hoàn toàn với
/// hàm `getWorkDate` trên máy chủ Node.js.
abstract final class SchoolDateUtils {
  static const Duration _vietnamOffset = Duration(hours: 7);

  /// Chuyển một thời điểm bất kỳ sang giờ chuẩn Việt Nam (`UTC+7`).
  static DateTime toSchoolDateTime(DateTime dateTime) {
    return dateTime.toUtc().add(_vietnamOffset);
  }

  /// Trả về chuỗi ngày làm việc hiện tại dạng `YYYY-MM-DD` theo múi giờ nhà trường.
  static String todayWorkDateKey({DateTime? now}) {
    return formatWorkDateKey(toSchoolDateTime(now ?? DateTime.now()));
  }

  /// Định dạng đối tượng [DateTime] thành khóa ngày `YYYY-MM-DD`.
  static String formatWorkDateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Định dạng ngày hiển thị tiếng Việt `dd/MM/yyyy` từ chuỗi ISO hoặc `YYYY-MM-DD`.
  static String formatVietnameseDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse(rawDate.trim());
    if (parsed == null) return rawDate;
    final schoolTime = rawDate.length == 10 ? parsed : toSchoolDateTime(parsed);
    final day = schoolTime.day.toString().padLeft(2, '0');
    final month = schoolTime.month.toString().padLeft(2, '0');
    return '$day/$month/${schoolTime.year}';
  }

  /// Định dạng ngày giờ hiển thị tiếng Việt `HH:mm - dd/MM/yyyy`.
  static String formatVietnameseDateTime(DateTime? dateTime) {
    if (dateTime == null) return '—';
    final vn = toSchoolDateTime(dateTime);
    final hour = vn.hour.toString().padLeft(2, '0');
    final minute = vn.minute.toString().padLeft(2, '0');
    final day = vn.day.toString().padLeft(2, '0');
    final month = vn.month.toString().padLeft(2, '0');
    return '$hour:$minute - $day/$month/${vn.year}';
  }

  /// Kiểm tra khoảng từ [startDateKey] đến [endDateKey] (`YYYY-MM-DD`) có chứa
  /// ít nhất một ngày học từ Thứ Hai đến Thứ Sáu hay không (theo quy tắc đơn nghỉ).
  static bool hasAtLeastOneWeekday(String startDateKey, String endDateKey) {
    final start = DateTime.tryParse(startDateKey);
    final end = DateTime.tryParse(endDateKey);
    if (start == null || end == null || start.isAfter(end)) return false;

    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      if (d.weekday >= DateTime.monday && d.weekday <= DateTime.friday) {
        return true;
      }
    }
    return false;
  }

  /// Định dạng số tiền VNĐ dễ đọc (ví dụ: `1.500.000 đ`).
  static String formatCurrencyVnd(num amount) {
    final intValue = amount.round();
    final isNegative = intValue < 0;
    final digits = intValue.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return '${isNegative ? '-' : ''}$buffer đ';
  }
}
