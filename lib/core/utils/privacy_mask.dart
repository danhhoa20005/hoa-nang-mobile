import '../formatting/formatters.dart';

/// Che thông tin nhạy cảm (lương, SĐT, email, CCCD/BHXH/MST/STK) khỏi nhìn trộm màn hình.
///
/// NOTE: Quy tắc che đồng bộ `frontend/src/utils/privacyMask.js` (commit `0d45b0d` trên Khoa):
/// - Mặc định ẩn (`revealed: false`), người dùng chủ động bấm nút mắt để xem tạm thời.
/// - Không thay thế phân quyền server; chỉ tăng lớp riêng tư trên thiết bị.
abstract final class PrivacyMask {
  static final RegExp _nonDigits = RegExp(r'\D');

  /// Che số tiền khác 0 thành `***.***.*** ₫`; khi [revealed] = true hiển thị đầy đủ.
  static String money(int? amount, {required bool revealed, String locale = 'vi', String emptyText = '—'}) {
    if (amount == null) return emptyText;
    if (!revealed && amount != 0) return '***.***.*** ₫';
    return Formatters.money(amount, locale);
  }

  /// Che số điện thoại: giữ 3 số đầu và 3 số cuối (`090****113`).
  static String phone(String? raw, {required bool revealed, String emptyText = '—'}) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return emptyText;
    if (revealed) return value;
    final digits = value.replaceAll(_nonDigits, '');
    if (digits.length <= 4) return '****';
    if (digits.length <= 7) {
      return '${digits.substring(0, 2)}***${digits.substring(digits.length - 2)}';
    }
    return '${digits.substring(0, 3)}****${digits.substring(digits.length - 3)}';
  }

  /// Che email: giữ tối đa 2 ký tự đầu phần local (`do***@gmail.com`).
  static String email(String? raw, {required bool revealed, String emptyText = '—'}) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return emptyText;
    if (revealed) return value;
    final at = value.indexOf('@');
    if (at <= 0) return '****';
    final local = value.substring(0, at);
    final domain = value.substring(at);
    final prefix = local.length <= 2 ? local.substring(0, 1) : local.substring(0, 2);
    return '$prefix***$domain';
  }

  /// Che mã định danh (CCCD, BHXH, MST, số tài khoản ngân hàng): giữ 4 ký tự cuối (`********1234`).
  static String code(String? raw, {required bool revealed, String emptyText = '—'}) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return emptyText;
    if (revealed) return value;
    if (value.length <= 4) return '****';
    final hiddenLen = (value.length - 4).clamp(4, 8);
    return '${'*' * hiddenLen}${value.substring(value.length - 4)}';
  }
}
