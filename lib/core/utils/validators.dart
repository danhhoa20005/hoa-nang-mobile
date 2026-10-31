/// Các hàm kiểm tra tính hợp lệ đầu vào đối chiếu với ràng buộc của máy chủ Node.js.
abstract final class Validators {
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._-]{3,50}$');
  static final RegExp _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  /// Kiểm tra tên đăng nhập (3-50 ký tự chữ, số, dấu chấm, gạch dưới, gạch ngang).
  static String? validateUsername(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Vui lòng nhập tên đăng nhập.';
    }
    if (!_usernamePattern.hasMatch(trimmed)) {
      return 'Tên đăng nhập gồm 3-50 ký tự chữ, số, ., _, -';
    }
    return null;
  }

  /// Kiểm tra mật khẩu theo quy định của `authController.js` (8-72 ký tự).
  static String? validatePassword(String value) {
    if (value.isEmpty) {
      return 'Vui lòng nhập mật khẩu.';
    }
    if (value.length < 8 || value.length > 72) {
      return 'Mật khẩu phải có từ 8 đến 72 ký tự.';
    }
    return null;
  }

  /// Kiểm tra lý do xin nghỉ học theo `attendanceController.js` (5-1000 ký tự).
  static String? validateLeaveReason(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 5 || trimmed.length > 1000) {
      return 'Lý do xin nghỉ cần từ 5 đến 1000 ký tự.';
    }
    return null;
  }

  /// Kiểm tra giờ đón dự kiến theo `pickupController.js` (để trống hoặc dạng `HH:mm`).
  static String? validateExpectedPickupTime(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (!_timePattern.hasMatch(trimmed)) {
      return 'Giờ đón dự kiến phải có dạng HH:mm (ví dụ: 16:30).';
    }
    return null;
  }
}
