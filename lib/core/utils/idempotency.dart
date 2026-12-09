import 'dart:math';

/// Sinh khóa bất biến `Idempotency-Key` chuẩn UUID v4 (36 ký tự, dùng `Random.secure()`).
///
/// SECURITY: Mọi thao tác tiền tệ (`POST /finance/payment`, `/expenses`,
/// `/operating-expense-requests`, `/operating-expenses`, `/refund-requests/:id/pay`)
/// và chuyển lớp (`POST /students/:id/transfer`) bắt buộc gửi header `Idempotency-Key`
/// (16–128 ký tự) để backend chống ghi đúp khi mạng chập chờn.
String generateIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  String hex(int b) => b.toRadixString(16).padLeft(2, '0');
  final buf = StringBuffer();
  for (var i = 0; i < 16; i++) {
    if (i == 4 || i == 6 || i == 8 || i == 10) buf.write('-');
    buf.write(hex(bytes[i]));
  }
  return buf.toString();
}

/// Quản lý khóa `Idempotency-Key` theo phiên biểu mẫu tiền tệ / chuyển lớp (`BIZ-03`):
/// - Giữ nguyên cùng một khóa khi người dùng thử lại cùng một payload (chống ghi đúp khi mạng chập chờn).
/// - Tự động xoay sang UUID v4 mới nếu người dùng sửa số tiền/phương thức/tham chiếu/lớp sau một lần gửi lỗi,
///   tránh backend trả kết quả hoặc lỗi `409` của payload cũ (trừ khi caller truyền `pinnedKey` cố định trong test).
final class IdempotencyKeySlot {
  IdempotencyKeySlot({String? pinnedKey, String Function()? generator})
    : _pinnedKey = pinnedKey,
      _generator = generator ?? generateIdempotencyKey,
      _currentKey = pinnedKey ?? (generator ?? generateIdempotencyKey)();

  final String? _pinnedKey;
  final String Function() _generator;
  String _currentKey;
  String? _lastSignature;

  String get currentKey => _currentKey;

  String resolveForPayload(String signature) {
    if (_pinnedKey == null && _lastSignature != null && _lastSignature != signature) {
      _currentKey = _generator();
    }
    _lastSignature = signature;
    return _currentKey;
  }
}
